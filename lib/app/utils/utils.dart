import 'dart:ui';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class Utils {
  static void showFullScreenLoader({String message = "", bool backgroundBlur = false}) {
    BotToast.showCustomLoading(toastBuilder: (cancelFunc) {
      return Stack(alignment: Alignment.center, children: [ BackdropFilter(filter: ImageFilter.blur(sigmaX: 5,
          sigmaY: 5), child: Container(color: backgroundBlur ? Colors.black.withOpacity(0.05) : CupertinoColors.black, width: double.infinity, height: double.
      infinity
        ,
      )
        ,
      )
        , Container(padding: const EdgeInsets.all(15), decoration: const BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.all(Radius.circular(8)),), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center, children: [ CircularProgressIndicator(backgroundColor: CupertinoColors.black, color: AppColors.BLUE,), Visibility(visible: message.isNotEmpty, child: Padding(padding: EdgeInsets.only(top: 10), child: Text(message, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 20),),),)],),),
      ],);
    },);
  }

  static void showLoader({String message = ""}) {
    BotToast.showCustomLoading(toastBuilder: (cancelFunc) {
      return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: const BorderRadius.all(Radius.circular(8)),), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center, children: [ CircularProgressIndicator(backgroundColor: CupertinoColors.black, color: AppColors.BLUE,), Visibility(visible: message.isNotEmpty, child: Padding(padding: EdgeInsets.only(top: 10), child: Text(message, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 20),),),)],),);
    },);
  }

  static void closeLoader() {
    BotToast.closeAllLoading();
  }

  static int getTodayEpochTimestamp() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return startOfDay.millisecondsSinceEpoch ~/ 1000; // convert to seconds
  }
}