import 'package:get/get.dart';
import 'package:smart_ring/app/modules/signup_screen_module/signup_screen_controller.dart';

class SignUpScreenBindings implements Bindings{
  @override
  void dependencies() {
   Get.put(SignUpScreenController());
  }
}