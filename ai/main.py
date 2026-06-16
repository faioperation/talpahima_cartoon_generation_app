from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from PIL import Image, ImageFilter
import torch
from dataclasses import dataclass
from typing import Tuple, Union
import numpy as np
import torch.nn as nn
import torch.nn.functional as F
from diffusers.configuration_utils import ConfigMixin, register_to_config
from diffusers.models.modeling_utils import ModelMixin
from diffusers.utils import BaseOutput
from torchvision.models.resnet import BasicBlock
import mediapipe as mp
import io
import requests

app = FastAPI(title="Head Segmentation API")

# ------------------ MODEL DEFINITIONS ------------------
@dataclass
class HeadSegmentationModelOutput(BaseOutput):
    sample: torch.Tensor

class SimpleResNetEncoder(nn.Module):
    def __init__(self, out_channels, depth=5, in_channels=3):
        super().__init__()
        self._depth = depth
        self._out_channels = out_channels
        self._in_channels = in_channels
        self.conv1 = nn.Conv2d(in_channels, 64, kernel_size=7, stride=2, padding=3, bias=False)
        self.bn1 = nn.BatchNorm2d(64)
        self.relu = nn.ReLU(inplace=True)
        self.maxpool = nn.MaxPool2d(kernel_size=3, stride=2, padding=1)
        self._in_channels = 64
        self.layer1 = self._make_layer(64, 3)
        self.layer2 = self._make_layer(128, 4, stride=2)
        self.layer3 = self._make_layer(256, 6, stride=2)
        self.layer4 = self._make_layer(512, 3, stride=2)

    def _make_layer(self, out_channels, blocks, stride=1):
        downsample = None
        if stride != 1:
            downsample = nn.Sequential(
                nn.Conv2d(self._in_channels, out_channels, kernel_size=1, stride=stride, bias=False),
                nn.BatchNorm2d(out_channels),
            )
        layers = [BasicBlock(self._in_channels, out_channels, stride, downsample)]
        self._in_channels = out_channels
        layers.extend(BasicBlock(out_channels, out_channels) for _ in range(1, blocks))
        return nn.Sequential(*layers)

    def get_stages(self):
        return [
            nn.Sequential(self.conv1, self.bn1, self.relu),
            nn.Sequential(self.maxpool, self.layer1),
            self.layer2,
            self.layer3,
            self.layer4,
        ]

    def forward(self, x):
        stages = self.get_stages()
        features = [x]
        for i in range(len(stages)):
            x = stages[i](x)
            features.append(x)
        return features

class Conv2dReLU(nn.Sequential):
    def __init__(self, in_channels, out_channels, kernel_size, padding=0, stride=1):
        conv = nn.Conv2d(in_channels, out_channels, kernel_size, stride=stride, padding=padding, bias=False)
        relu = nn.ReLU(inplace=True)
        bn = nn.BatchNorm2d(out_channels)
        super(Conv2dReLU, self).__init__(conv, bn, relu)

class SegmentationHead(nn.Sequential):
    def __init__(self, in_channels, out_channels, kernel_size=3, upsampling=1):
        conv2d = nn.Conv2d(in_channels, out_channels, kernel_size=kernel_size, padding=kernel_size // 2)
        upsampling = nn.UpsamplingBilinear2d(scale_factor=upsampling) if upsampling > 1 else nn.Identity()
        super().__init__(conv2d, upsampling)

class DecoderBlock(nn.Module):
    def __init__(self, in_channels, skip_channels, out_channels):
        super().__init__()
        self.conv1 = Conv2dReLU(in_channels + skip_channels, out_channels, kernel_size=3, padding=1)
        self.conv2 = Conv2dReLU(out_channels, out_channels, kernel_size=3, padding=1)

    def forward(self, x, skip=None):
        x = F.interpolate(x, scale_factor=2, mode="nearest")
        if skip is not None:
            x = torch.cat([x, skip], dim=1)
        x = self.conv1(x)
        x = self.conv2(x)
        return x

class UnetDecoder(nn.Module):
    def __init__(self, encoder_channels, decoder_channels, n_blocks=5):
        super().__init__()
        if n_blocks != len(decoder_channels):
            raise ValueError(f"Model depth is {n_blocks}, but you provide `decoder_channels` for {len(decoder_channels)} blocks.")
        encoder_channels = encoder_channels[1:]
        encoder_channels = encoder_channels[::-1]
        head_channels = encoder_channels[0]
        in_channels = [head_channels] + list(decoder_channels[:-1])
        skip_channels = list(encoder_channels[1:]) + [0]
        out_channels = decoder_channels
        self.center = nn.Identity()
        blocks = [DecoderBlock(in_ch, skip_ch, out_ch) for in_ch, skip_ch, out_ch in zip(in_channels, skip_channels, out_channels)]
        self.blocks = nn.ModuleList(blocks)

    def forward(self, *features):
        features = features[1:]
        features = features[::-1]
        head = features[0]
        skips = features[1:]
        x = self.center(head)
        for i, decoder_block in enumerate(self.blocks):
            skip = skips[i] if i < len(skips) else None
            x = decoder_block(x, skip)
        return x

class HeadSegmentationModel(ModelMixin, ConfigMixin):
    @register_to_config
    def __init__(self, in_channels: int = 3, out_channels: int = 2, encoder_depth: int = 5, input_resolution: int = 512):
        super().__init__()
        block_out_channels = (3, 64, 64, 128, 256, 512)
        self.encoder = SimpleResNetEncoder(out_channels=block_out_channels, depth=encoder_depth, in_channels=in_channels)
        decoder_channels = [input_resolution // (2 ** i) for i in range(encoder_depth)]
        self.decoder = UnetDecoder(encoder_channels=block_out_channels, decoder_channels=decoder_channels, n_blocks=encoder_depth)
        self.segmentation_head = SegmentationHead(in_channels=decoder_channels[-1], out_channels=out_channels, kernel_size=3)

    def forward(self, x: torch.Tensor) -> Union[Tuple[torch.Tensor], Tuple[torch.Tensor, torch.Tensor]]:
        features = self.encoder(x)
        decoder_output = self.decoder(*features)
        masks = self.segmentation_head(decoder_output)
        return HeadSegmentationModelOutput(sample=masks)

class HeadSegmentationPipeline:
    def __init__(self, model_name_or_path: str, device: torch.device = torch.device('cpu')):
        self.device = device
        self.model = HeadSegmentationModel.from_pretrained(model_name_or_path)
        self.model.to(self.device)
        self.model.eval()

    def preprocess(self, image: Image.Image) -> torch.Tensor:
        image = image.convert("RGB")
        image = image.resize((self.model.config.input_resolution, self.model.config.input_resolution))
        image = np.array(image).astype(np.float32) / 255.0
        image = (image - np.array([0.485, 0.456, 0.406])) / np.array([0.229, 0.224, 0.225])
        return torch.tensor(image).permute(2, 0, 1).unsqueeze(0).to(self.device, dtype=torch.float32)

    def postprocess(self, output: torch.Tensor, original_image: Image.Image) -> Image.Image:
        output = output.squeeze().argmax(dim=0).cpu().numpy().astype(np.uint8) * 255
        output = Image.fromarray(output)
        return output.resize(original_image.size, Image.Resampling.NEAREST)

    def __call__(self, image: Image.Image) -> Image.Image:
        preprocessed_image = self.preprocess(image)
        with torch.no_grad():
            model_output = self.model(preprocessed_image)
        return self.postprocess(model_output.sample, original_image=image)

# ------------------ HELPER FUNCTIONS ------------------
def detect_face_box(img: Image.Image, mp_face):
    rgb = np.array(img.convert("RGB"))
    results = mp_face.process(rgb)
    if not results.detections:
        return None
    d = results.detections[0].location_data.relative_bounding_box
    W, H = img.size
    x = int(d.xmin * W)
    y = int(d.ymin * H)
    w = int(d.width * W)
    h = int(d.height * H)
    return x, y, w, h

def smart_head_crop(img, face_box):
    alpha = np.array(img)[:, :, 3]
    rows = np.any(alpha > 0, axis=1)
    cols = np.any(alpha > 0, axis=0)
    if not rows.any() or not cols.any():
        return img
    y_indices = np.where(rows)[0]
    x_indices = np.where(cols)[0]
    content_top = y_indices[0]
    content_bottom = y_indices[-1]
    content_left = x_indices[0]
    content_right = x_indices[-1]
    if face_box is not None:
        fx, fy, fw, fh = face_box
        extended_top = max(0, fy - int(fh * 0.8))
        final_top = min(content_top, extended_top)
        face_bottom = fy + fh
        max_bottom = face_bottom + int(fh * 0.20)
        final_bottom = min(content_bottom, max_bottom)
        final_left = content_left
        final_right = content_right
    else:
        final_top = content_top
        final_bottom = content_bottom
        final_left = content_left
        final_right = content_right
    return img.crop((final_left, final_top, final_right, final_bottom))

def smooth_edges(img, blur_radius=3):
    alpha = img.split()[3]
    alpha_smooth = alpha.filter(ImageFilter.GaussianBlur(blur_radius))
    img.putalpha(alpha_smooth)
    return img

def add_side_padding(img, side_padding_percent=15):
    width, height = img.size
    extra_width = int(width * side_padding_percent / 100)
    new_width = width + (extra_width * 2)
    new_canvas = Image.new('RGBA', (new_width, height), (0, 0, 0, 0))
    new_canvas.paste(img, (extra_width, 0), img)
    return new_canvas

# ------------------ LOAD MODEL ON STARTUP ------------------
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
pipe = None
mp_face = None

@app.on_event("startup")
async def load_model():
    global pipe, mp_face
    print(f"Loading model on device: {device}")
    pipe = HeadSegmentationPipeline("okaris/head-segmentation", device=device)
    mp_face = mp.solutions.face_detection.FaceDetection(
        model_selection=1,
        min_detection_confidence=0.4
    )
    print("Model loaded successfully!")

# ------------------ POST ENDPOINT ------------------
from pydantic import BaseModel

class ImageRequest(BaseModel):
    image_url: str

@app.post("/segment-head/")
async def segment_head(request: ImageRequest):
    """
    Provide an image URL and get back the segmented head with background removed
    """
    try:
        # Download image from URL
        import requests
        response = requests.get(request.image_url, timeout=10)
        response.raise_for_status()
        orig = Image.open(io.BytesIO(response.content)).convert("RGB")
        W, H = orig.size
        
        # Detect face
        box = detect_face_box(orig, mp_face)
        
        if box:
            x, y, w, h = box
            face_center_x = x + w // 2
            face_center_y = y + h // 2
            crop_size = int(max(w, h) * 1.8)
        else:
            face_center_x = W // 2
            face_center_y = H // 2
            crop_size = min(W, H)
        
        # Create crop region
        x1 = max(0, face_center_x - crop_size)
        y1 = max(0, face_center_y - crop_size)
        x2 = min(W, face_center_x + crop_size)
        y2 = min(H, face_center_y + crop_size)
        
        cropped = orig.crop((x1, y1, x2, y2))
        
        # Segment with ML model
        mask_crop = pipe(cropped)
        
        # Map mask back to full image
        full_mask = Image.new("L", orig.size, 0)
        mask_resized = mask_crop.resize((x2 - x1, y2 - y1), Image.Resampling.BILINEAR)
        full_mask.paste(mask_resized, (x1, y1))
        
        # Apply mask
        orig_rgba = orig.convert("RGBA")
        orig_np = np.array(orig_rgba)
        mask_np = np.array(full_mask)
        alpha = (mask_np > 128).astype(np.uint8) * 255
        orig_np[..., 3] = alpha
        result = Image.fromarray(orig_np, mode="RGBA")
        
        # Smart crop, smooth edges, add padding
        result_cropped = smart_head_crop(result, box)
        result_cropped = smooth_edges(result_cropped, blur_radius=3)
        final_result = add_side_padding(result_cropped, side_padding_percent=15)
        
        # Convert to bytes for response
        img_byte_arr = io.BytesIO()
        final_result.save(img_byte_arr, format='PNG')
        img_byte_arr.seek(0)
        
        return StreamingResponse(img_byte_arr, media_type="image/png")
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Processing error: {str(e)}")

@app.get("/")
async def root():
    return {
        "message": "Head Segmentation API",
        "endpoint": "/segment-head/",
        "method": "POST",
        "usage": "Upload an image file to get segmented head"
    }

# Run with: uvicorn main:app --reload