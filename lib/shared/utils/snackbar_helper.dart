import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';

/// Helper class for showing themed snackbars throughout the app.
/// Uses app theme colors instead of default gray/blank colors.
class SnackbarHelper {
  SnackbarHelper._();

  /// Shows a success snackbar with green background
  static void success(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.check_circle,
        color: Colors.white,
      ),
    );
  }

  /// Shows an error snackbar with red background
  static void error(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: const Icon(
        Icons.error,
        color: Colors.white,
      ),
    );
  }

  /// Shows a warning snackbar with amber background
  static void warning(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.warning,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.warning,
        color: Colors.white,
      ),
    );
  }

  /// Shows an info snackbar with primary (orange) background
  static void info(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.info,
        color: Colors.white,
      ),
    );
  }

  /// Shows a restriction snackbar with neutral gray background
  static void restriction(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.gray600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.block,
        color: Colors.white,
      ),
    );
  }

  /// Generic snackbar with custom color
  static void themed(
    String title,
    String message, {
    Color? backgroundColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor ?? AppColors.primary,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: duration,
      icon: icon != null
          ? Icon(
              icon,
              color: Colors.white,
            )
          : null,
    );
  }
}
