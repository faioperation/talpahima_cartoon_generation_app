import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/features/components/background_component.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:cartoon_app/features/utils/storage_services.dart';

class PageOneScreen extends StatefulWidget {
  const PageOneScreen({super.key});

  @override
  State<PageOneScreen> createState() => _PageOneScreenState();
}

class _PageOneScreenState extends State<PageOneScreen> {
  bool _isCheckingUser = true;

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    String? existingUserId = await UserStorage.getUserId();

    if (existingUserId != null) {
      debugPrint("User ID exists: $existingUserId");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.goNamed(RouteName.homePageScreen);
      });
    } else {
      String newId = await UserStorage.getOrCreateUserId();
      debugPrint("New User ID created: $newId");
    }

    setState(() {
      _isCheckingUser = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: BackgroundComponent(
        child: SingleChildScrollView(
          child: SizedBox(
            height: 120.h,
            child: Stack(
              children: [
                Positioned(
                  top: 30.h,
                  left: 6.w,
                  right: 6.w,
                  child: Image.asset(
                    ImagesPath.firstScreenAvatar,
                    alignment: Alignment.center,
                    fit: BoxFit.contain,
                    height: 60.h,
                    width: 75.w,
                  ),
                ),

                Positioned(
                  top: 65.h,
                  left: 10.w,
                  right: 10.w,
                  child: Column(
                    children: [
                      Image.asset(
                        ImagesPath.recTangler,
                        alignment: Alignment.center,
                        fit: BoxFit.contain,
                        height: 3.h,
                        width: 20.w,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        AppConstants.pageOneTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.appTitleTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: AppFontSize.titleTextFontSize.sp,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        AppConstants.pageOneDescription,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          // ignore: deprecated_member_use
                          color: AppColors.appDesTextColor.withOpacity(
                            AppColors.appDesTextColorOpasity,
                          ),
                          fontWeight: FontWeight.w500,
                          fontSize: AppFontSize.desTextFontSize.sp,
                        ),
                      ),
                      SizedBox(height: 2.h),

                      SizedBox(
                        height: 5.h,
                        width: 60.w,
                        child: GredientButton(
                          buttonText: AppConstants.buttonText,
                          buttonIcon: AllAppIcons.arrowIcon,
                          onPressed: _onClickButton,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onClickButton() {
    context.pushNamed(RouteName.onboardingPageTwoScreen);
  }
}
