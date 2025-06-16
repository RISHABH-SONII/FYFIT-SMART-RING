import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/theme/app_colors.dart';
import 'package:smart_ring/app/theme/app_text_theme.dart';

void showSnackbar(String title, String message) {
  final context = Get.context;
  if (context == null) return;

  final snackBar = SnackBar(
    content: TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500), // Animation duration
      curve: Curves.easeOutBack, // Smooth entrance curve
      tween: Tween<double>(begin: 0.0, end: 1.0), // Scale from 0 to 1
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 15,color: AppColors.WHITE_IVORY,fontWeight: FontWeight.w200),
          ),
          0.5.kh,
          Text(
            message,
            style: TextStyle(fontSize: 13,color: AppColors.WHITE_IVORY,fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
    duration: const Duration(seconds: 2),
    backgroundColor: CupertinoColors.activeBlue,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(15),
        topLeft: Radius.circular(15),
      ),
    ),
    // margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
    // behavior: SnackBarBehavior.floating, // Similar to Get.snackbar positioning
    dismissDirection: DismissDirection.horizontal,
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}