import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Radius scale — `--lk-radius-*`.
abstract final class LovyRadius {
  static double get sm => 10.r;
  static double get md => 14.r;
  static double get lg => 20.r;
  static double get xl => 28.r;
  static double get sheet => 34.r;

  /// `--lk-radius-pill` (999px).
  static const double pill = 999;

  /// Card radius used by the memory coverflow cards in the design.
  static double get card => 34.r;

  /// Phone frame radius on the canvas.
  static double get frame => 48.r;
}

/// 4pt spacing scale — `--lk-space-*`.
abstract final class LovySpace {
  static double get s1 => 4.w;
  static double get s2 => 8.w;
  static double get s3 => 12.w;
  static double get s4 => 16.w;
  static double get s5 => 20.w;
  static double get s6 => 24.w;
  static double get s8 => 32.w;
  static double get s10 => 40.w;

  /// Horizontal padding of every screen body in the design (20px).
  static double get bodyH => 20.w;
}

/// Type scale — `--lk-font-size-*` with the Nunito family.
abstract final class LovyType {
  static const String family = 'Nunito';

  static TextStyle get caption => TextStyle(
    fontFamily: family,
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  static TextStyle get footnote => TextStyle(
    fontFamily: family,
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  static TextStyle get body => TextStyle(
    fontFamily: family,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  static TextStyle get callout => TextStyle(
    fontFamily: family,
    fontSize: 17.sp,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  static TextStyle get title3 => TextStyle(
    fontFamily: family,
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  static TextStyle get title2 => TextStyle(
    fontFamily: family,
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  static TextStyle get title1 => TextStyle(
    fontFamily: family,
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  /// The 66px day counter on the home coverflow card.
  static TextStyle get counter => TextStyle(
    fontFamily: family,
    fontSize: 66.sp,
    fontWeight: FontWeight.w900,
    height: 1,
    letterSpacing: -0.03 * 66.sp,
  );
}

/// Motion tokens — `--lk-duration-*` / `--lk-ease`.
abstract final class LovyMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);

  /// `cubic-bezier(0.32, 0.72, 0, 1)`
  static const Cubic ease = Cubic(0.32, 0.72, 0, 1);
}
