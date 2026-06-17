import 'package:cartoon_app/app/constant/images_path.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AppBarComponent extends StatelessWidget implements PreferredSizeWidget {
  const AppBarComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo image
          SizedBox(
            width: 25.w,
            height: kToolbarHeight,
            child: Image.asset(
              //ImagesPath.homeAppBarImage,
              ImagesPath.appLogo,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
