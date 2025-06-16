import 'package:smart_ring/app/modules/b_l_e_screen_module/b_l_e_screen_controller.dart';
import 'package:get/get.dart';


class BLEScreenBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BLEScreenController());
  }
}