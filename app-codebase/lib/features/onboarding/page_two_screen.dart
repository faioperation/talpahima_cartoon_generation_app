import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';

class PageTwoScreen extends StatefulWidget {
  const PageTwoScreen({super.key});

  @override
  State<PageTwoScreen> createState() => _PageTwoScreenState();
}

class _PageTwoScreenState extends State<PageTwoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommonBackground(
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 22.h),
                Image(
                  image: AssetImage(ImagesPath.screenTwoAvatar),
                  alignment: Alignment.center,
                  fit: BoxFit.contain,
                  width: 90.w,
                ),
                SizedBox(height: 2.h),
                Image(
                  image: AssetImage(ImagesPath.recTanglerTwo),
                  alignment: Alignment.center,
                  fit: BoxFit.contain,
                  height: 3.h,
                  width: 20.w,
                ),
                SizedBox(height: 1.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: Text(
                    AppConstants.pageTwoTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.appTitleTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: AppFontSize.titleTextFontSize.sp,
                    ),
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  AppConstants.pageTwoDescription,
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
                    buttonText: AppConstants.pageTwoButtonText,
                    buttonIcon: AllAppIcons.arrowIcon,
                    onPressed: onClickButton,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void onClickButton() {
    GoRouter.of(context).goNamed(RouteName.homePageScreen);
  }
}
