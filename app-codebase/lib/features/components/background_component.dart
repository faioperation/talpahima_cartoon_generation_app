import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:cartoon_app/features/onboarding/after_background.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class BackgroundComponent extends StatelessWidget {
  const BackgroundComponent({super.key, required this.child});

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

          const AfterBackground(),

          SafeArea(child: child),
        ],
      ),
    );
  }
}
