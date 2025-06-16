import 'package:smart_ring/app/modules/dash_board_screen_module/dash_board_screen_controller.dart';
import 'package:get/get.dart';


class DashBoardScreenBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashBoardScreenController());
  }
}