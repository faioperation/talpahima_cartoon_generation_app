import 'dart:io';
import 'dart:typed_data';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:cartoon_app/features/image_picker_not_need/face_cropper.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:image/image.dart' as img;

class ShowImageScreen extends StatefulWidget {
  final String imagePath;

  const ShowImageScreen({super.key, required this.imagePath});

  @override
  State<ShowImageScreen> createState() => _ShowImageScreenState();
}

class _ShowImageScreenState extends State<ShowImageScreen> {
  int selectedIndex = 0;
  Uint8List? faceBytes; // Store cropped face bytes
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFace();
  }

  Future<void> _loadFace() async {
    setState(() {
      loading = true;
    });

    Uint8List? face = await FaceCropper.cropFaceFromImage(widget.imagePath);


    if (face == null) {
      await showMessage(context, "Please select a image with face");
      Navigator.pop(context);

    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(" Successfully detect face ")));
    }

    if (face != null) {
      setState(() {
        faceBytes = face;
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Preview Image"),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            tooltip: 'Save Png',
            onPressed: () {
              saveOnlyPng(context);
            },
          ),

          IconButton(
            icon: Icon(Icons.share),
            tooltip: 'Share Image',
            onPressed: () {
              saveOnlyJpeg(context);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: loading
                ? CircularProgressIndicator()
                : faceBytes != null
                ? Image.memory(faceBytes!, fit: BoxFit.contain)
                : Icon(Icons.person, size: 200),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.themeColors,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  separatorBuilder: (_, _) => const SizedBox(width: 3),
                  itemBuilder: (context, index) {
                    final isSelected = selectedIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: 80,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.grey[800],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            "hello",
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> convertJpgToPng(Uint8List jpegBytes, String pngPath) async {
    final image = img.decodeJpg(jpegBytes);
    if (image != null) {
      final pngBytes = Uint8List.fromList(img.encodePng(image));
      await File(pngPath).writeAsBytes(pngBytes);
    }
  }

  Future<void> saveOnlyJpeg(BuildContext context) async {
    if (faceBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No face detected!")));
      return;
    }

    String folderPath = "/storage/emulated/0/Download/${AppConstants.appName}";

    final directory = Directory(folderPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String jpegPath = "$folderPath/cropped_face_$timestamp.jpg";

    await File(jpegPath).writeAsBytes(faceBytes!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved JPEG successfully!\n$jpegPath")),
    );
  }

  Future<void> saveOnlyPng(BuildContext context) async {
    if (faceBytes == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No face detected!")));
      return;
    }

    String folderPath = "/storage/emulated/0/Download/${AppConstants.appName}";

    final directory = Directory(folderPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String pngPath = "$folderPath/cropped_face_$timestamp.png";

    await convertJpgToPng(faceBytes!, pngPath);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved PNG successfully!\n$pngPath")),
    );
  }

  Future<void> showMessage(BuildContext context, String message) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      title: Text("Enter your name"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }
}
