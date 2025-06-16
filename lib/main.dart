import 'dart:math';
import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:fluttermoji/fluttermojiCustomizer.dart';
import 'package:fluttermoji/fluttermojiSaveWidget.dart';
import 'package:fluttermoji/fluttermojiThemeData.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/dash_board_screen_page.dart';
import 'package:smart_ring/app/modules/login_screen_module/login_screen_page.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';
import 'app/app_service/ble_service.dart';
import 'app/app_service/service_manager.dart';
import 'app/app_widget/size_config.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_colors.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp( MyApp());
  // runApp(
  //   DevicePreview(
  //     enabled: !kReleaseMode,
  //     builder: (context) => MyApp(), // Wrap your app
  //   ),
  // );
}



class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final botToastBuilder = BotToastInit();
    return Builder(builder: (context) {
      AppSizes().init(context);
      return GetMaterialApp(
        title: 'Smart Ring',
        debugShowCheckedModeBanner: false,
        useInheritedMediaQuery:true,
        initialRoute: Routes.SPLASH_SCREEN,
        getPages: AppPages.pages,
        theme: ThemeData(
          primaryColor: AppColors.BG_COLOR,
        ),
        navigatorObservers: [BotToastNavigatorObserver()],
        builder: (context, child) {
          child = botToastBuilder(context, child);
          child = Directionality(
            textDirection: TextDirection.ltr,
            child: child,
          );
          return child;
        },
        initialBinding: BindingsBuilder(() {
          Get.put(ServiceManager());
          Get.put(BLEService());
        }),
      );
    });
  }
}
