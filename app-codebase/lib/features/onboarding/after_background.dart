import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AfterBackground extends StatelessWidget {
  const AfterBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Image(
      image: AssetImage(ImagesPath.afterImage),
      alignment: Alignment.center,
      height: 100.h,
      width: 100.w,
      fit: BoxFit.cover,
    );
  }
}
