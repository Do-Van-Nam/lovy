import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppColorExt extends ThemeExtension<AppColorExt> {
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color info;
  final Color infoBg;
  final Color border;
  final Color textHint;
  final Color textDisabled;

  const AppColorExt({
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.info,
    required this.infoBg,
    required this.border,
    required this.textHint,
    required this.textDisabled,
  });

  static const light = AppColorExt(
    success: AppColors.success,
    successBg: AppColors.successLight,
    warning: AppColors.warning,
    warningBg: AppColors.warningLight,
    info: AppColors.info,
    infoBg: AppColors.infoLight,
    border: AppColors.border,
    textHint: AppColors.textHint,
    textDisabled: AppColors.textDisabled,
  );

  static const dark = AppColorExt(
    success: AppColors.success,
    successBg: AppColors.successLight,
    warning: AppColors.warning,
    warningBg: AppColors.warningLight,
    info: AppColors.info,
    infoBg: AppColors.infoLight,
    border: AppColors.borderDark,
    textHint: AppColors.textHint,
    textDisabled: AppColors.textDisabled,
  );

  @override
  AppColorExt copyWith({
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? info,
    Color? infoBg,
    Color? border,
    Color? textHint,
    Color? textDisabled,
  }) {
    return AppColorExt(
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      border: border ?? this.border,
      textHint: textHint ?? this.textHint,
      textDisabled: textDisabled ?? this.textDisabled,
    );
  }

  @override
  AppColorExt lerp(ThemeExtension<AppColorExt>? other, double t) {
    if (other is! AppColorExt) return this;
    return AppColorExt(
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      border: Color.lerp(border, other.border, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
    );
  }
}
