import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/features/components/upload_card_widget.dart';
import 'package:flutter/material.dart';

class ImageUploadDialog {
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onCameraTap,
    required VoidCallback onGalleryTap,
  }) {
    return showDialog(
      context: context,
      builder: (context) => _ImageUploadDialogWidget(
        onCameraTap: onCameraTap,
        onGalleryTap: onGalleryTap,
      ),
    );
  }
}

class _ImageUploadDialogWidget extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const _ImageUploadDialogWidget({
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF130E25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upload your Image',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                uploadCardWidget(
                  context,
                  icon: AllAppIcons.cameraCardIcon,
                  label: "Take Photo",
                  onTap: onCameraTap,
                ),
                const SizedBox(width: 15),
                uploadCardWidget(
                  context,
                  icon: AllAppIcons.galleryCardIcon,
                  label: "Open Gallery",
                  onTap: onGalleryTap,
                ),
              ],
            ),
            const SizedBox(height: 30),
            _buildBackButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE94E91), Color(0xFFA349A4)],
          ),
          borderRadius: BorderRadius.circular(25),
        ),
        child: const Text(
          "Back to Home",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // Handle card button presses
  void onPressed(String cardTitle) {
    // if (cardTitle == AppConstants.cameraText) {
    //   _pickFromCamera();
    // } else if (cardTitle == AppConstants.galleryText) {
    //   _pickFromGallery();
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text("This is a file!"),
    //       duration: Duration(seconds: 2),
    //     ),
    //   );
    // }
  }
}
