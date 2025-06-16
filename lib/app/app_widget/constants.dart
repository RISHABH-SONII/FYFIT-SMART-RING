import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smart_ring/app/app_widget/sample_widget.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/pages/advertisement.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/pages/home_page.dart';
import '../modules/dash_board_screen_module/pages/history.dart';
import '../modules/dash_board_screen_module/pages/profile_page.dart';

List<Widget> screens = [
  HomePage(),
  History(),
  Advertisement(),
  ProfilePage(),
];

List<BoxShadow> shadow = [
  BoxShadow(
    color: Colors.black.withOpacity(0.15), // Grey shadow
    spreadRadius: 1, // Spread the shadow
    blurRadius: 5, // Soft edges
    offset: Offset(0, 0),
  )
];

double animatedPositionedLEftValue(int currentIndex) {
  if (screens.length == 5) {
    switch (currentIndex) {
      case 0:
        return AppSizes.blockSizeHorizontal * 5.5;
      case 1:
        return AppSizes.blockSizeHorizontal * 22.5;
      case 2:
        return AppSizes.blockSizeHorizontal * 39.5;
      case 3:
        return AppSizes.blockSizeHorizontal * 56.5;
      case 4:
        return AppSizes.blockSizeHorizontal * 73.5;
      default:
        return 0;
    }
  } else {
    switch (currentIndex) {
      case 0:
        return AppSizes.blockSizeHorizontal * 7.65;
      case 1:
        return AppSizes.blockSizeHorizontal * 28.65;
      case 2:
        return AppSizes.blockSizeHorizontal * 50.2;
      case 3:
        return AppSizes.blockSizeHorizontal * 71.25;
      default:
        return 0;
    }
  }
}

List<Color> dynamicColor = [
  CupertinoColors.systemPink,
  CupertinoColors.activeGreen,
  CupertinoColors.activeBlue,
  CupertinoColors.systemYellow,
];

LinearGradient gradient(Color color) {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      color.withOpacity(0.8),
      color.withOpacity(0.5),
      Colors.transparent,
    ],
  );
}
