# AI Pipeline Documentation

This application orchestrates two separate AI modules to achieve cartoon avatar generation:
1. **Cartoonification** (Cloud API via Replicate)
2. **Head Segmentation & Cropping** (Local Deep Learning service via FastAPI)

---

## 1. Cartoonification Pipeline (Replicate)

The initial style transfer stage shifts the input photo into a cartoon style.

* **Provider**: Replicate Cloud API
* **Model**: `flux-kontext-apps/cartoonify`
* **Trigger**: Triggered via `POST /api/upload` (for initial upload) and `POST /api/regenerate/:originalId` (for subsequent variants).
* **Input**: Data URI representing the base64-encoded image:
  ```json
  {
    "input_image": "data:image/jpeg;base64,..."
  }
  ```
* **Output**: A binary stream of the cartoonified image, converted into a buffer and stored under the `/uploads/temp/` directory.

---

## 2. Head Segmentation & Cropping Pipeline (Local FastAPI)

Once a user selects their preferred cartoon version, they trigger the final avatar download. This runs a multi-step segmentation and composition pipeline to cut out the head and format it cleanly.

* **Host**: Python container (`ai-service` inside the docker network).
* **Endpoint**: `POST /segment-head/`
* **Models**:
  1. **Face Detection**: Google MediaPipe Face Detection API (`mp.solutions.face_detection`).
  2. **Head Segmentation**: PyTorch U-Net model using a ResNet encoder initialized with pre-trained weights from Hugging Face: `okaris/head-segmentation`.

```
                       +----------------------------------+
                       |       Input Cartoon Image        |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       | MediaPipe Face Detection Box     |
                       +----------------------------------+
                                  /            \
                       (Face Detected)       (No Face Detected)
                              /                    \
                             v                      v
             [Crop size = max(w,h)*1.8]     [Crop size = min(W,H)]
                             \                      /
                              \                    /
                               v                  v
                       +----------------------------------+
                       |    Cropped Face/Head Region      |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       |   PyTorch Head Segmentation      |
                       |       (U-Net + ResNet)           |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       |      Full-Size Alpha Mask        |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       |   Composite Head (Transparent)   |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       |       Post-Processing:           |
                       | 1. Smart Crop                    |
                       | 2. Edge Smoothing (Gaussian)     |
                       | 3. Add Side Padding (15%)        |
                       +----------------------------------+
                                        |
                                        v
                       +----------------------------------+
                       |        Final PNG Avatar          |
                       +----------------------------------+
```

### Post-Processing Steps

1. **Smart Head Crop**: Fits a bounding box around the active pixels (non-zero alpha) and extends it around the face coordinates (if face bounding box is present) to capture the head/hair completely.
2. **Edge Smoothing**: Applies a Gaussian blur (radius: 3) to the Alpha channel of the RGBA output to eliminate pixelated artifacts around the cut edges.
3. **Side Padding**: Dynamically inserts transparent padding (15% on each side) to ensure the face is centered and not clipped when displayed in round avatar frames in the mobile app.
