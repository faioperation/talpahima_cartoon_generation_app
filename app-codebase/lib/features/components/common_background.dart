import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class CommonBackground extends StatelessWidget {
  const CommonBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image(
            image: AssetImage(ImagesPath.bgImage),
            alignment: Alignment.center,
            height: 100.h,
            width: 100.w,
            fit: BoxFit.cover,
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}
