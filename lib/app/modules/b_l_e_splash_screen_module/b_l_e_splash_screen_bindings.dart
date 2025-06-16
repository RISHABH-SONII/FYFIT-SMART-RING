import 'package:get/get.dart';
import 'package:smart_ring/app/modules/b_l_e_splash_screen_module/b_l_e_splash_screen_controller.dart';

class BLESplashScreenBindings implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BLESplashScreenController());
  }
}
