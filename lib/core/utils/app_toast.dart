import 'package:errantconnect_mobile/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

enum AppToastType { success, error, info }

class AppToast {
  const AppToast._();

  static Future<bool?> success(String message) =>
      show(message, type: AppToastType.success);

  static Future<bool?> error(String message) =>
      show(message, type: AppToastType.error);

  static Future<bool?> info(String message) => show(message);

  static Future<bool?> show(String message,
      {AppToastType type = AppToastType.info}) {
    final color = switch (type) {
      AppToastType.success => AppColors.success,
      AppToastType.error => AppColors.error,
      AppToastType.info => AppColors.primary,
    };

    return Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 14,
    );
  }
}
