import 'package:flutter/material.dart';
import 'package:fluffy_drop/core/theme/app_colors.dart';

extension ContextExtensions on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  void popOrHome() {
    final navigator = Navigator.of(this);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }
}
