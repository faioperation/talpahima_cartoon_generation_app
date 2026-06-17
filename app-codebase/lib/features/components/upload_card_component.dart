import 'package:cartoon_app/features/components/gredient_button.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class UploadCardComponent extends StatelessWidget {
  const UploadCardComponent({
    super.key,
    required this.onPressed,
    required this.buttonText,
    required this.cardIcon, this.fontSize=16, this.iconSize=18,
  });

  final VoidCallback onPressed;
  final String buttonText;
  final IconData cardIcon;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(0.5.h),
      child: Container(
        height: 20.h,
        width: 25.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(1.h),
          color: Colors.transparent,
          border: Border.all(color: const Color(0xFF9A1F9A), width: 0.5.w),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (bounds) {
                return const LinearGradient(
                  colors: [Color(0xFFFD4D91), Color(0xFF9A1F9A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds);
              },
              child: Icon(
                cardIcon,
                size: 6.h,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 1.h),
            SizedBox(
              height: 5.h,
              width: 40.w,
              child: GredientButton(
                buttonText: buttonText,
                onPressed: onPressed,
                iconSize: iconSize.sp,
                fontSize: fontSize.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
