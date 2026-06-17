import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/app_icon_size.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class ButtonComponent extends StatelessWidget {
  const ButtonComponent({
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
      height: 4.h,
      width: 50.w,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF9A1F9A), width: 0.5.w),
        color: Color(0xFF2B1836),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (buttonIcon != null) ...[
              Icon(buttonIcon, color: Colors.white, size: AppIconSize.buttonIconSize.sp),
              SizedBox(width: 3.w),
            ],
            Text(
              buttonText,
              style: TextStyle(color: Colors.white,fontSize: AppFontSize.buttonFontSize.sp),
            ),
          ],
        ),
      ),
    );
  }
}
