import 'dart:io';
import 'package:cartoon_app/app/constant/all_app_icons.dart';
import 'package:cartoon_app/app/constant/app_constants.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/app_icon_size.dart';
import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/features/components/app_bar_without_title.dart';
import 'package:cartoon_app/features/components/button_component.dart';
import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import '../../app/routes/route_name.dart';

class ConfirmScreen extends StatefulWidget {
  final String imagePath;
  const ConfirmScreen({super.key, required this.imagePath});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  bool imageLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppBarWithoutTitle(),
      body: CommonBackground(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            children: [
              Spacer(),

              Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.file(
                          File(widget.imagePath),
                          height: 39.h,
                          width: 86.w,
                          fit: BoxFit.cover,
                          frameBuilder:
                              (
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
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }
                              },
                        ),
                      ],
                    ),
                  ),

                  Center(
                    child: Image.asset(
                      ImagesPath.imageFrame,
                      height: 39.h,
                      width: 90.w,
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
                      buttonText: AppConstants.cancelBtnText,
                      buttonIcon: AllAppIcons.cancelBtnIcon,
                      fontSize: AppFontSize.buttonFontSize.sp,
                      iconSize: AppIconSize.buttonIconSize.sp,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 45.w,
                    height: 5.h,
                    child: GredientButton(
                      buttonText: AppConstants.confirnBtnText,
                      buttonIcon: AllAppIcons.confirmBtnIcon,
                      fontSize: AppFontSize.buttonFontSize,
                      iconSize: AppIconSize.buttonIconSize.sp,
                      onPressed: onPressed,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }

  void onPressed() {
    GoRouter.of(context).pushNamed(
      RouteName.photoProcessingScreen,
      extra: {"imagePath": widget.imagePath},
    );
  }
}
