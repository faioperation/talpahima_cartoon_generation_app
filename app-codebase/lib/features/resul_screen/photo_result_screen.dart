import 'dart:io';
import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/app_icon_size.dart';
import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/app/routes/part_of_import.dart';
import 'package:cartoon_app/data/services/api_service.dart';
import 'package:cartoon_app/features/components/alert_dialog_component.dart';
import 'package:cartoon_app/features/components/app_bar_with_buttom_widget.dart';
import 'package:cartoon_app/features/components/button_component.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PhotoResultScreen extends StatefulWidget {
  final String imagePath;
  final String? originalId;
  final String? originalUrl;
  final String? cartoonId;
  final String? cartoonUrl;

  const PhotoResultScreen({
    super.key,
    required this.imagePath,
    this.originalId,
    this.originalUrl,
    this.cartoonId,
    this.cartoonUrl,
  });

  @override
  State<PhotoResultScreen> createState() => _PhotoResultScreenState();
}

class _PhotoResultScreenState extends State<PhotoResultScreen> {
  bool imageLoading = true;
  bool isSaving = false;
  bool isSharing = false;
  bool isRegenerating = false;
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBarWithButtomWidget(
        buttonText: "Regenerate",
        buttonIcon: Icons.refresh,
        onButtonPressed: _onClickRegenarateButton,
      ),
      body: Stack(
        children: [
          CommonBackground(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Column(
                children: [
                  Spacer(),
                  Stack(
                    children: [
                      Center(
                        child: _buildCartoonImage(),
                      ),
                      Center(
                        child: Image(
                          height: 39.3.h,
                          width: 93.w,
                          image: AssetImage(ImagesPath.imageFrame),
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 45.w,
                        height: 5.h,
                        child: ButtonComponent(
                          buttonText: AppConstants.saveBtnText,
                          buttonIcon: AllAppIcons.saveBtnText,
                          fontSize: AppFontSize.buttonFontSize.sp,
                          iconSize: AppIconSize.buttonIconSize.sp,
                          onPressed: onPressedSave,
                        ),
                      ),
                      SizedBox(
                        width: 45.w,
                        height: 5.h,
                        child: GredientButton(
                          buttonText: AppConstants.shareBtnText,
                          buttonIcon: AllAppIcons.shareBtnText,
                          fontSize: AppFontSize.buttonFontSize.sp,
                          iconSize: AppIconSize.buttonIconSize.sp,
                          onPressed: onPressedShare,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                ],
              ),
            ),
          ),
          // Loading overlay
          if (isSaving || isSharing || isRegenerating)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.appColor),
                    SizedBox(height: 2.h),
                    Text(
                      _getLoadingText(),
                      style: TextStyle(color: Colors.white, fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getLoadingText() {
    if (isSaving) return "Saving...";
    if (isSharing) return "Sharing...";
    if (isRegenerating) return "Regenerating...";
    return "Loading...";
  }

  Widget _buildCartoonImage() {
    if (widget.cartoonUrl != null && widget.cartoonUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.cartoonUrl!,
        height: 39.h,
        width: 86.w,
        fit: BoxFit.cover,
        placeholder: (context, url) => SizedBox(
          height: 39.h,
          width: 86.w,
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
        errorWidget: (context, url, error) => _buildLocalImage(),
      );
    }
    
    return _buildLocalImage();
  }

  Widget _buildLocalImage() {
    return Image.file(
      File(widget.imagePath),
      height: 39.h,
      width: 86.w,
      fit: BoxFit.cover,
      frameBuilder: (
        BuildContext context,
        Widget child,
        int? frame,
        bool wasSynchronouslyLoaded,
      ) {
        if (wasSynchronouslyLoaded || frame != null) {
          Future.delayed(Duration.zero, () {
            if (mounted) {
              setState(() => imageLoading = false);
            }
          });
          return child;
        } else {
          return SizedBox(
            height: 39.h,
            width: 86.w,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }
      },
    );
  }

  Future<void> onPressedShare() async {
    if (widget.cartoonUrl == null || widget.cartoonUrl!.isEmpty) {
      _showError("No cartoon image to share");
      return;
    }

    try {
      setState(() => isSharing = true);
      
      final tempDir = await getTemporaryDirectory();
      final fileName = 'cartoon_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savePath = '${tempDir.path}/$fileName';
      
      final savedPath = await _apiService.downloadImageToFile(
        widget.cartoonUrl!,
        savePath,
      );
      
      if (savedPath != null) {
        await Share.shareXFiles(
          [XFile(savedPath)],
          text: 'Check out my cartoon created with ${AppConstants.appName}!',
        );
      } else {
        _showError("Failed to download image for sharing");
      }
    } catch (e) {
      debugPrint('❌ Share error: $e');
      _showError("Failed to share: $e");
    } finally {
      if (mounted) {
        setState(() => isSharing = false);
      }
    }
  }

  Future<void> onPressedSave() async {
    if (widget.cartoonId == null || widget.cartoonId!.isEmpty) {
      _showError("No cartoon to save");
      return;
    }

    try {
      setState(() => isSaving = true);
      
      final response = await _apiService.downloadCartoon(widget.cartoonId!);
      
      if (response.success) {
        debugPrint('✅ Download API successful!');
        debugPrint('🎭 Face URL: ${response.downloadedFace.faceUrl}');
        
        final directory = await getApplicationDocumentsDirectory();
        final fileName = 'face_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savePath = '${directory.path}/$fileName';
        
        final savedPath = await _apiService.downloadImageToFile(
          response.downloadedFace.faceUrl,
          savePath,
        );
        
        if (savedPath != null) {
          _showSuccess("Image saved successfully!");
          
          if (mounted) {
            homeScreenKey.currentState?.refreshData();
            GoRouter.of(context).go(RouteName.homePageScreen);
          }
        } else {
          _showError("Failed to save image to device");
        }
      } else {
        _showError("Failed to process image");
      }
    } catch (e) {
      debugPrint('❌ Save error: $e');
      _showError("Failed to save: $e");
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Future<void> _onClickRegenarateButton() async {
    if (widget.originalId == null || widget.originalId!.isEmpty) {
      _showError("Cannot regenerate: missing original ID");
      return;
    }

    try {
      setState(() => isRegenerating = true);
      
      final response = await _apiService.regenerateCartoon(widget.originalId!);
      
      if (response.success && response.cartoons.isNotEmpty) {
        debugPrint('✅ Regenerate successful! Got ${response.count} cartoons');
        
        if (mounted) {
          GoRouter.of(context).pushReplacementNamed(
            RouteName.reGenarateImageScreen,
            extra: {
              "imagePath": widget.imagePath,
              "originalId": response.original.id,
              "originalUrl": response.original.imageUrl,
              "cartoons": response.cartoons.map((c) => {
                "id": c.id,
                "imageUrl": c.imageUrl,
              }).toList(),
            },
          );
        }
      } else {
        _showError("Failed to regenerate cartoon");
      }
    } catch (e) {
      debugPrint('❌ Regenerate error: $e');
      _showError("Failed to regenerate: $e");
    } finally {
      if (mounted) {
        setState(() => isRegenerating = false);
      }
    }
  }

  void _showError(String message) {
    CustomAlertDialog.show(
      context: context,
      title: "Error",
      message: message,
      confirmText: "OK",
      showCancel: false,
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }
}
