import 'package:flutter/widgets.dart';

class AppSizes {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;

  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;
  }
}
extension SizeExtension on num {
  /// Returns a SizedBox with height relative to the screen height
  SizedBox get kh => SizedBox(height: (this / 100) * AppSizes.screenHeight);
  /// Returns a SizedBox with width relative to the screen width
  SizedBox get kw => SizedBox(width: (this / 100) * AppSizes.screenWidth);
  /// Returns a height with height relative to the screen height
  double get height => (this / 100) * AppSizes.screenHeight;
  /// Returns a width with width relative to the screen width
  double get width => (this / 100) * AppSizes.screenWidth;
}