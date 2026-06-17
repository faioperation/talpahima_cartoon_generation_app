import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/data/models/downloaded_face_model.dart';
import 'package:cartoon_app/data/services/api_service.dart';
import 'package:cartoon_app/features/components/alert_dialog_component.dart';
import 'package:cartoon_app/features/components/app_bar_component.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:cartoon_app/features/components/floating_button_component.dart';
import 'package:cartoon_app/features/components/grid_view_component.dart';
import 'package:cartoon_app/features/home/widget/image_upload_dialog.dart';
import 'package:cartoon_app/features/utils/face_checker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

class HomeScreen extends StatefulWidget {
  final bool shouldRefresh;
  
  const HomeScreen({super.key, this.shouldRefresh = false});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  
  XFile? _pickedImage;
  bool loading = false;
  bool isLoadingFaces = true;
  List<DownloadedFaceModel> downloadedFaces = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDownloadedFaces();
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDownloadedFaces();
    }
  }

  void refreshData() {
    _loadDownloadedFaces();
  }

  Future<void> _loadDownloadedFaces() async {
    try {
      if (mounted) {
        setState(() => isLoadingFaces = true);
      }
      
      final response = await _apiService.getDownloadedFaces();
      
      if (response.success && mounted) {
        setState(() {
          downloadedFaces = response.downloadedFaces;
          isLoadingFaces = false;
        });
        debugPrint('✅ Loaded ${downloadedFaces.length} downloaded faces');
      } else if (mounted) {
        setState(() => isLoadingFaces = false);
      }
    } catch (e) {
      debugPrint('❌ Error loading faces: $e');
      if (mounted) {
        setState(() => isLoadingFaces = false);
      }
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
      appBar: AppBarComponent(),
      floatingActionButton: FloatingButtonComponent(
        floatingIcon: AllAppIcons.flotingButtonIcon,
        onPressed: _onClickFlotingButton,
      ),
      body: Stack(
        children: [
          CommonBackground(
            child: RefreshIndicator(
              onRefresh: _loadDownloadedFaces,
              color: AppColors.appColor,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 1.5.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Image.asset(
                            ImagesPath.homeImage,
                            width: 100.w,
                            fit: BoxFit.contain,
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.w),
                            child: SizedBox(
                              width: 50.w,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConstants.homeTitleText,
                                    style: TextStyle(
                                      color: AppColors.appTitleTextColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: AppFontSize.titleTextFontSize.sp,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    AppConstants.homeDesText,
                                    style: TextStyle(
                                      color: AppColors.appDesTextColor.withValues(
                                        alpha: AppColors.appDesTextColorOpasity,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      fontSize: AppFontSize.desTextFontSize.sp,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  SizedBox(
                                    height: 5.h,
                                    width: 50.w,
                                    child: GredientButton(
                                      buttonText: AppConstants.uploadPhotoBtnText,
                                      buttonIcon: AllAppIcons.uploadPhotoBtnIcon,
                                      onPressed: onClickButton,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 1.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppConstants.homeBodyText,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15.sp,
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
                      SizedBox(height: 5.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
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

  void onClickButton() {
    GoRouter.of(context).pushNamed(RouteName.photoUploadScreen);
  }

  Future<void> _onClickFlotingButton() async {
    ImageUploadDialog.show(
      context,
      onCameraTap: () {
        context.pop();
        onPressed(AppConstants.cameraText);
        debugPrint("Camera Clicked");
      },
      onGalleryTap: () {
        context.pop();
        onPressed(AppConstants.galleryText);
        debugPrint("Gallery Clicked");
      },
    );
  }
}
