import '../../app/modules/b_l_e_screen_module/b_l_e_screen_page.dart';
import '../../app/modules/b_l_e_screen_module/b_l_e_screen_bindings.dart';
import 'package:smart_ring/app/modules/signup_screen_module/signup_screen_bindings.dart';
import 'package:smart_ring/app/modules/signup_screen_module/signup_screen_page.dart';

import '../../app/modules/login_screen_module/login_screen_page.dart';
import '../../app/modules/login_screen_module/login_screen_bindings.dart';
import '../../app/modules/splash_screen_module/splash_screen_page.dart';
import '../../app/modules/splash_screen_module/splash_screen_bindings.dart';
import '../../app/modules/dash_board_screen_module/dash_board_screen_bindings.dart';
import '../../app/modules/dash_board_screen_module/dash_board_screen_page.dart';
import 'package:get/get.dart';

import '../modules/b_l_e_splash_screen_module/b_l_e_splash_screen_bindings.dart';
import '../modules/b_l_e_splash_screen_module/b_l_e_splash_screen_page.dart';

part './app_routes.dart';


abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.DASH_BOARD_SCREEN,
      page: () => DashBoardScreenPage(),
      binding: DashBoardScreenBinding(),
    ),
    GetPage(
      name: Routes.SPLASH_SCREEN,
      page: () => SplashScreenPage(),
      binding: SplashScreenBinding(),
    ),
    GetPage(
      name: Routes.LOGIN_SCREEN,
      page: () => LoginScreenPage(),
      binding: LoginScreenBinding(),
    ),
    GetPage(
      name: Routes.SIGN_UP_SCREEN,
      page: () => SignUpScreenPage(),
      binding: SignUpScreenBindings(),
    ),
    GetPage(
      name: Routes.B_L_E_SPLASH_SCREEN,
      page: () => BLESplashScreenPage(),
      binding: BLESplashScreenBindings(),
    ),
    GetPage(
      name: Routes.B_L_E_SCREEN,
      page: () => BLEScreenPage(),
      binding: BLEScreenBinding(),
    ),
  ];
}
