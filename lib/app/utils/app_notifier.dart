import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_colors.dart';

class AppNotifier {
  static void showSuccess(String title, String message) {
    Get.rawSnackbar(
      snackStyle: SnackStyle.FLOATING,
      isDismissible: true,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      backgroundColor: Colors.transparent,
      snackPosition: SnackPosition.TOP,
      borderRadius: 16,
      overlayBlur: 0,
      messageText: _buildToast(
        title: title,
        message: message,
        color: AppColors.accentGreen,
        icon: Icons.check_circle,
      ),
    );
  }

  static void showError(String title, String message) {
    Get.rawSnackbar(
      snackStyle: SnackStyle.FLOATING,
      isDismissible: true,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      backgroundColor: Colors.transparent,
      snackPosition: SnackPosition.TOP,
      borderRadius: 16,
      overlayBlur: 0,
      messageText: _buildToast(
        title: title,
        message: message,
        color: AppColors.priorityHigh,
        icon: Icons.error_outline,
      ),
    );
  }

  static Widget _buildToast({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.35), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.35), width: 1),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
