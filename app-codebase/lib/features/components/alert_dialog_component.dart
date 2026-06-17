import 'package:cartoon_app/app/constant/app_colors.dart';
import 'package:flutter/material.dart';

class CustomAlertDialog {
  static Future<void> show({
    required BuildContext context,
    String title = "Alert",
    required String message,
    String cancelText = "Cancel",
    String confirmText = "OK",
    VoidCallback? onConfirm,
    bool showCancel = true,
  }) async {
    return showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: AppColors.alertBgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: Colors.white, // White text
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(color: Colors.white), // White text
          ),
          actions: [
            if (showCancel)
              TextButton(
                child: Text(cancelText, style: TextStyle(color: Colors.white)),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            TextButton(
              child: Text(confirmText, style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(ctx).pop();
                if (onConfirm != null) onConfirm();
              },
            ),
          ],
        );
      },
    );
  }
}
