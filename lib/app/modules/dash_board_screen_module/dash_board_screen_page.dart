import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/dash_board_screen_controller.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

import '../../app_widget/bottom_nav_bar.dart';
import '../../app_widget/constants.dart';
import '../../app_widget/size_config.dart';


class DashBoardScreenPage extends StatelessWidget {
  DashBoardScreenController controller = Get.put(DashBoardScreenController());
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: []);
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(statusBarColor: AppColors.WHITE_IVORY, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light));
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.WHITE_IVORY,
        body: Stack(
          children: [
            Positioned.fill(
                child: PageView(
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (value) {
                    controller.currentIndex.value = value;
                  },
                  controller: controller.mPageController,
                  children: screens,
                )),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Obx(() => Visibility(
                visible: MediaQuery.of(context).viewInsets.bottom > 0 ?false:true,
                child: BottomNavBar(onPressed: (val){
                  controller.animateToPage(val);
                  controller.currentIndex.value = val;
                }, currentIndex: controller.currentIndex.value),
              )),
            ),
          ],
        ),
      ),
    );
  }
}
