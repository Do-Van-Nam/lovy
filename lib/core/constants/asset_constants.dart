// core/constants/asset_constants.dart
// Chứa đường dẫn đến các asset (image, icon, lottie...)
class AssetConstants {
  AssetConstants._();

  // Images
  static const String imagePath = 'assets/images/';
  static const String logoImage = '${imagePath}logo.png';
  static const String placeholderImage = '${imagePath}placeholder.png';

  // Icons
  static const String iconPath = 'assets/icons/';

  static const String icTest = '${iconPath}ic_test.svg';
  static const String icHome = '${iconPath}ic_nav_home.svg';

  // Animations
  static const String animationPath = 'assets/animations/';
  static const String loadingAnimation = '${animationPath}loading.json';
}
