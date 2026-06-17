import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/data/models/downloaded_face_model.dart';
import 'package:cartoon_app/data/services/api_service.dart';
import 'package:cartoon_app/features/components/alert_dialog_component.dart';
import 'package:cartoon_app/features/components/app_bar_without_title.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:cartoon_app/features/components/grid_view_component.dart';
import 'package:cartoon_app/features/components/upload_card_widget.dart';
import 'package:cartoon_app/features/utils/face_checker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

class UploadPhotoScreen extends StatefulWidget {
  const UploadPhotoScreen({super.key});

  @override
  State<UploadPhotoScreen> createState() => _UploadPhotoScreenState();
}

class _UploadPhotoScreenState extends State<UploadPhotoScreen> {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  
  XFile? _pickedImage;
  bool loading = false;
  bool isLoadingFaces = true;
  List<DownloadedFaceModel> downloadedFaces = [];

  @override
  void initState() {
    super.initState();
    _loadDownloadedFaces();
  }

  Future<void> _loadDownloadedFaces() async {
    try {
      setState(() => isLoadingFaces = true);
      
      final response = await _apiService.getDownloadedFaces();
      
      if (response.success) {
        setState(() {
          downloadedFaces = response.downloadedFaces;
          isLoadingFaces = false;
        });
      } else {
        setState(() => isLoadingFaces = false);
      }
    } catch (e) {
      debugPrint('❌ Error loading faces: $e');
      setState(() => isLoadingFaces = false);
    }
  }

  Future<void> _pickFromCamera() async {
    XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
      _moveToCartoonScreen();
    }
  }

  Future<void> _pickFromGallery() async {
    XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
      _moveToCartoonScreen();
    }
  }

  void _moveToCartoonScreen() {
    setState(() {
      loading = true;
    });
    checkFace(_pickedImage!.path);
  }

  Future<void> checkFace(String imagePath) async {
    bool detected = await FaceChecker.isFaceAvailable(imagePath);

    if (!mounted) return;
    
    if (detected) {
      setState(() {
        loading = false;
      });
      GoRouter.of(context).pushNamed(
        RouteName.photoConfirmScreen,
        extra: {"imagePath": _pickedImage!.path},
      );
    } else {
      setState(() {
        loading = false;
      });
      CustomAlertDialog.show(
        context: context,
        title: AppConstants.alertTitleText,
        message: AppConstants.alertDesText,
        confirmText: AppConstants.alertBtnText,
        showCancel: false,
      );
    }
  }

  void onPressed(String cardTitle) {
    if (cardTitle == AppConstants.cameraText) {
      _pickFromCamera();
    } else if (cardTitle == AppConstants.galleryText) {
      _pickFromGallery();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("This is a file!"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBarWithoutTitle(),
      body: Stack(
        children: [
          // Main content
          CommonBackground(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.5.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Upload photo",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        uploadCardWidget(
                          context,
                          icon: AllAppIcons.cameraCardIcon,
                          label: AppConstants.cameraText,
                          onTap: () {
                            onPressed(AppConstants.cameraText);
                          },
                        ),
                        SizedBox(width: 2.w),
                        uploadCardWidget(
                          context,
                          icon: AllAppIcons.galleryCardIcon,
                          label: AppConstants.galleryText,
                          onTap: () {
                            onPressed(AppConstants.galleryText);
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          textAlign: TextAlign.center,
                          AppConstants.photoUploadBodyText,
                          style: TextStyle(
                            color: AppColors.bodyTextColor,
                            fontSize: AppFontSize.bodyTextFontSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (downloadedFaces.isNotEmpty)
                          Text(
                            "(${downloadedFaces.length})",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12.sp,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    GridViewConponent(
                      downloadedFaces: downloadedFaces,
                      isLoading: isLoadingFaces,
                      onRefresh: _loadDownloadedFaces,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Loader overlay
          if (loading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.appColor),
              ),
            ),
        ],
      ),
    );
  }
}
