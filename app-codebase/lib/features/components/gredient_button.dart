import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/app_icon_size.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class GredientButton extends StatelessWidget {
  const GredientButton({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.buttonIcon,
    this.fontSize = 15,
    this.iconSize = 18,
  });

  final String buttonText;
  final double fontSize;
  final double iconSize;
  final IconData? buttonIcon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5.h,
      width: 50.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.gredientColorList,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppFontSize.buttonRadious),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppFontSize.buttonRadious),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              buttonText,
              style: TextStyle(color: AppColors.gredientBtnTextColor, fontSize: AppFontSize.buttonFontSize.sp),
            ),
            if (buttonIcon != null) ...[
              SizedBox(width: 3.w),
              Icon(buttonIcon, color: AppColors.gredientBtnIconColor, size: AppIconSize.buttonIconSize.sp),
            ],
          ],
        ),
      ),
    );
  }
}
