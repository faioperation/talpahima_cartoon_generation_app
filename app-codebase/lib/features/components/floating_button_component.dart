import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class FloatingButtonComponent extends StatelessWidget {
  const FloatingButtonComponent({super.key, required this.onPressed, required this.floatingIcon});

  final VoidCallback onPressed;
  final IconData floatingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
        width: 15.w,
        height: 15.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFFD4D91), Color(0xFF9A1F9A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 2.h,
              offset: Offset(0, 1.h),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.add, size: 6.w, color: Colors.white),
        ),
      );
  }
}