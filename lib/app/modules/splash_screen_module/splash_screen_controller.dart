import 'package:get/get.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';

import '../../routes/app_pages.dart';


class SplashScreenController extends GetxController{
  // @override
  // void onInit() {
  //   // TODO: implement onInit
  //   super.onInit();
  //   startTimer();
  // }
  // void startTimer() async{
  //   await Future.delayed(const Duration(milliseconds: 300), () {
  //     Get.offAllNamed(Routes.LOGIN_SCREEN);
  //   });
  // }

  @override
  void onInit() {
    super.onInit();
    _checkLoginAndNavigate();
  }

  void _checkLoginAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Show splash briefly
    String? token = await UserPref.getToken();

    if (token?.isNotEmpty ?? false) {
      Get.offAllNamed(Routes.DASH_BOARD_SCREEN); // Navigate to dashboard
    } else {
      Get.offAllNamed(Routes.LOGIN_SCREEN); // Navigate to login
    }
  }
}
