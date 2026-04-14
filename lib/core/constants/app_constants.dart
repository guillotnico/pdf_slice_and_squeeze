/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appTitle = 'PDF Slicer';
  static const String appSubtitle = 'Extract & combine pages';

  static const double maxContentWidth = 960;
  static const double thumbnailTargetWidth = 220;
  static const double thumbnailMinScale = 0.35;
  static const double thumbnailJpegQuality = 0.8;

  static const double gridItemMinWidth = 155;
  static const int gridMinColumns = 2;
  static const int gridMaxColumns = 7;
  static const double gridSpacing = 14;
  static const double gridAspectRatio = 0.72;

  static const Duration exportConfirmDuration = Duration(seconds: 3);
  static const Duration animationFast = Duration(milliseconds: 180);
}
