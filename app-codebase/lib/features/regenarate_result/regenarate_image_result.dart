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
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

class RegenarateImageResult extends StatefulWidget {
  final String? imagePath;
  final String? originalId;
  final String? originalUrl;
  final List<Map<String, dynamic>>? cartoons;

  const RegenarateImageResult({
    super.key,
    this.imagePath,
    this.originalId,
    this.originalUrl,
    this.cartoons,
  });

  @override
  State<RegenarateImageResult> createState() => _RegenarateImageResultState();
}

class _RegenarateImageResultState extends State<RegenarateImageResult> {
  int _selectedIndex = 0;
  bool isSaving = false;
  bool isSharing = false;
  bool isRegenerating = false;
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> get cartoons => widget.cartoons ?? [];

  String? get selectedCartoonId {
    if (cartoons.isEmpty || _selectedIndex >= cartoons.length) return null;
    return cartoons[_selectedIndex]['id'];
  }

  String? get selectedCartoonUrl {
    if (cartoons.isEmpty || _selectedIndex >= cartoons.length) return null;
    return cartoons[_selectedIndex]['imageUrl'];
  }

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
                        child: _buildSelectedImage(),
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
                  
                  if (cartoons.isNotEmpty)
                    _buildCartoonSelector(),
                  
                  SizedBox(height: 15),
                  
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
                      // Share Button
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

  Widget _buildSelectedImage() {
    final imageUrl = selectedCartoonUrl;
    
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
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
        errorWidget: (context, url, error) => _buildPlaceholder(),
      );
    }
    
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 39.h,
      width: 86.w,
      color: Colors.grey[800],
      child: Center(
        child: Icon(Icons.image, size: 50, color: Colors.white54),
      ),
    );
  }

  Widget _buildCartoonSelector() {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8),
        itemCount: cartoons.length,
        separatorBuilder: (context, index) => SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cartoon = cartoons[index];
          final imageUrl = cartoon['imageUrl'] as String?;
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
            },
            child: Container(
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.pinkAccent,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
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
                          child: Icon(Icons.error, color: Colors.white54),
                        ),
                      )
                    : Container(
                        color: Colors.grey[800],
                        child: Icon(Icons.image, color: Colors.white54),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getLoadingText() {
    if (isSaving) return "Saving...";
    if (isSharing) return "Sharing...";
    if (isRegenerating) return "Regenerating...";
    return "Loading...";
  }

  Future<void> onPressedShare() async {
    final imageUrl = selectedCartoonUrl;
    if (imageUrl == null || imageUrl.isEmpty) {
      _showError("No cartoon image to share");
      return;
    }

    try {
      setState(() => isSharing = true);
      
      final tempDir = await getTemporaryDirectory();
      final fileName = 'cartoon_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savePath = '${tempDir.path}/$fileName';
      
      final savedPath = await _apiService.downloadImageToFile(imageUrl, savePath);
      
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
    final cartoonId = selectedCartoonId;
    if (cartoonId == null || cartoonId.isEmpty) {
      _showError("No cartoon selected to save");
      return;
    }

    try {
      setState(() => isSaving = true);
      
      final response = await _apiService.downloadCartoon(cartoonId);
      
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
