import 'package:flutter/material.dart';

class AppColors {
  static const appColor = Color(0xFF9A1F9A);

  static const appTitleTextColor = Colors.white;
  static const appDesTextColor = Colors.white;
  static const appDesTextColorOpasity = 0.9;
  static const appGredientEleButtonTextColor = Colors.white;
  static const appEleButtonTextColor = Colors.white;

  static const bodyTextColor = Colors.white;

  static const gredientBtnTextColor = Colors.white;
  static const gredientBtnIconColor = Colors.white;
  static const eleBtnTextColor = Colors.white;

  static const gredientColorList = [Color(0xFFFD4D91), Color(0xFF9A1F9A)];

  static const LinearGradient gredientColor = LinearGradient(
    colors: [Color(0xFFFD4D91), Color(0xFF9A1F9A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const alertBgColor = Color(0xFF041628);

  static Color themeColors = Color(0xFF07ADAE);

  static MaterialColor getMaterialColor(Color color) {
    final int red = Colors.red as int;
    final int green = Colors.green as int;
    final int blue = Colors.blue as int;

    final Map<int, Color> shades = {
      50: Color.fromRGBO(red, green, blue, .1),
      100: Color.fromRGBO(red, green, blue, .2),
      200: Color.fromRGBO(red, green, blue, .3),
      300: Color.fromRGBO(red, green, blue, .4),
      400: Color.fromRGBO(red, green, blue, .5),
      500: Color.fromRGBO(red, green, blue, .6),
      600: Color.fromRGBO(red, green, blue, .7),
      700: Color.fromRGBO(red, green, blue, .8),
      800: Color.fromRGBO(red, green, blue, .9),
      900: Color.fromRGBO(red, green, blue, 1),
    };
    return MaterialColor(color.value, shades);
  }
}
