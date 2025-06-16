import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/modules/splash_screen_module/splash_screen_controller.dart';


class SplashScreenPage extends StatelessWidget {
  SplashScreenPage({super.key});
  SplashScreenController controller = Get.put(SplashScreenController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(),
    );
  }
}
