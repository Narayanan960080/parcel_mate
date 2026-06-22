import 'package:flutter/material.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

class SnackBarUtils {
  /// Displays an error SnackBar and logs the message to the console.
  static void showError(BuildContext context, String message, {dynamic error, StackTrace? stackTrace}) {
    debugPrint('🔴 [ERROR_SNACKBAR] $message');
    if (error != null) {
      debugPrint('   Details: $error');
    }
    if (stackTrace != null) {
      debugPrint('   StackTrace:\n$stackTrace');
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Displays a success SnackBar and logs the message to the console.
  static void showSuccess(BuildContext context, String message) {
    debugPrint('🟢 [SUCCESS_SNACKBAR] $message');
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accentGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Displays an info SnackBar and logs the message to the console.
  static void showInfo(BuildContext context, String message) {
    debugPrint('🔵 [INFO_SNACKBAR] $message');
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
