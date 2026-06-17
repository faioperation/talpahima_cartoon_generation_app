import 'package:flutter/material.dart';

class AppBarWithoutTitle extends StatelessWidget implements PreferredSizeWidget {
  const AppBarWithoutTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
