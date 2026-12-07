import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:flutter/services.dart';

enum SnackBarType { danger, success, info, warning }

class CustomSnackbar {
  static void showSnackBar(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
  }) {
    final Color backgroundColor = switch (type) {
      SnackBarType.danger => AppTheme.dangerColor,
      SnackBarType.success => AppTheme.successColor,
      SnackBarType.warning => AppTheme.warningColor,
      SnackBarType.info => AppTheme.infoColor,
    };

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
    );
  }

  static void success(BuildContext context, String message) {
    showSnackBar(context, message: message, type: SnackBarType.success);
  }

  static void danger(BuildContext context, String message) {
    HapticFeedback.vibrate();
    showSnackBar(context, message: message, type: SnackBarType.danger);
  }

  static void warning(BuildContext context, String message) {
    HapticFeedback.vibrate();
    showSnackBar(context, message: message, type: SnackBarType.warning);
  }

  static void info(BuildContext context, String message) {
    showSnackBar(context, message: message, type: SnackBarType.info);
  }
}
