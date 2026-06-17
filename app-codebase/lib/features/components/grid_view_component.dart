import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/data/models/downloaded_face_model.dart';
import 'package:cartoon_app/data/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GridViewConponent extends StatelessWidget {
  final List<DownloadedFaceModel> downloadedFaces;
  final bool isLoading;
  final VoidCallback? onRefresh;

  const GridViewConponent({
    super.key,
    this.downloadedFaces = const [],
    this.isLoading = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(4.h),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (downloadedFaces.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(4.h),
          child: Column(
            children: [
              Icon(Icons.image_not_supported, size: 50, color: Colors.white54),
              SizedBox(height: 1.h),
              Text(
                "No cartoons yet",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white54,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                "Upload a photo to create your first cartoon!",
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.white38,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: downloadedFaces.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1.w,
        mainAxisSpacing: 1.w,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final face = downloadedFaces[index];
        return InkWell(
          onTap: () {
            _showImagePreview(context, face);
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: face.faceUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey[800],
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[800],
                child: Center(
                  child: Icon(Icons.error, color: Colors.white54),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showImagePreview(BuildContext context, DownloadedFaceModel face) {
    showDialog(
      context: context,
      builder: (dialogContext) => _ImagePreviewDialog(face: face),
    );
  }
}

class _ImagePreviewDialog extends StatefulWidget {
  final DownloadedFaceModel face;

  const _ImagePreviewDialog({required this.face});

  @override
  State<_ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<_ImagePreviewDialog> {
  bool isSharing = false;
  final ApiService _apiService = ApiService();

  Future<void> _shareImage() async {
    try {
      setState(() => isSharing = true);

      final tempDir = await getTemporaryDirectory();
      final fileName = 'cartoon_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savePath = '${tempDir.path}/$fileName';

      final savedPath = await _apiService.downloadImageToFile(
        widget.face.faceUrl,
        savePath,
      );

      if (savedPath != null && mounted) {
        Navigator.pop(context);
        await Share.shareXFiles(
          [XFile(savedPath)],
          text: 'Check out my cartoon created with ${AppConstants.appName}!',
        );
      }
    } catch (e) {
      debugPrint('❌ Share error: $e');
    } finally {
      if (mounted) {
        setState(() => isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: widget.face.faceUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => Container(
                height: 200,
                color: Colors.grey[800],
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                color: Colors.grey[800],
                child: Center(
                  child: Icon(Icons.error, color: Colors.white54, size: 50),
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          if (isSharing)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    "Sharing...",
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Text(
                      "Close",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                // Share Button
                GestureDetector(
                  onTap: _shareImage,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFD4D91), Color(0xFF9A1F9A)],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.share, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text(
                          "Share",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
