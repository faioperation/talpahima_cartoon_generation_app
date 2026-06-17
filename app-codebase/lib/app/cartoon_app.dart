import 'package:cartoon_app/app/routes/part_of_import.dart';
import 'package:cartoon_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class CartoonApp extends StatefulWidget {
  const CartoonApp({super.key});

  @override
  State<CartoonApp> createState() => _CartoonAppState();
}

class _CartoonAppState extends State<CartoonApp> {
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp.router(
          title: 'Flutter Demo',
          debugShowCheckedModeBanner: false,
          theme: AppThemes.lightThemeData,
          themeMode: ThemeMode.system,
          darkTheme: AppThemes.lightThemeData,
          routerConfig: RouteConfig().goRouter,
        );
      },
    );
  }
}
