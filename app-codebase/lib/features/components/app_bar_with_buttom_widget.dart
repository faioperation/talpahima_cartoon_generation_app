import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter/services.dart';
import 'gredient_button.dart';
import 'package:cartoon_app/app/constant/app_font_size.dart';
import 'package:cartoon_app/app/constant/app_icon_size.dart';

class AppBarWithButtomWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String buttonText;
  final IconData? buttonIcon;
  final VoidCallback onButtonPressed;

  const AppBarWithButtomWidget({
    super.key,
    required this.buttonText,
    this.buttonIcon,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,

      iconTheme: const IconThemeData(color: Colors.white),
      foregroundColor: Colors.white,

      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),

      title: Row(
        children: [
          const Spacer(),
          SizedBox(
            width: 40.w,
            height: 5.h,
            child: GredientButton(
              buttonText: buttonText,
              buttonIcon: buttonIcon,
              fontSize: AppFontSize.buttonFontSize.sp,
              iconSize: AppIconSize.buttonIconSize.sp,
              onPressed: onButtonPressed,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
