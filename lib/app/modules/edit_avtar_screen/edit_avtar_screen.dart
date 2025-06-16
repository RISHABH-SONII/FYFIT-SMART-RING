import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:fluttermoji/fluttermojiCustomizer.dart';
import 'package:fluttermoji/fluttermojiSaveWidget.dart';
import 'package:fluttermoji/fluttermojiThemeData.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

class EditAvtarScreen extends StatelessWidget {
  const EditAvtarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor:AppColors.WHITE_IVORY,
        appBar: AppBar(
          backgroundColor: AppColors.WHITE_IVORY,
            leading: CupertinoButton(child: Icon(CupertinoIcons.back,color: Colors.black,size: 30), onPressed: (){
          Get.back();
        })),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: FluttermojiCircleAvatar(
                radius: 10.height,
                backgroundColor: AppColors.WHITE_LEVENDER,
              ),
            ),
            Spacer(),
            Row(
              children: [
                Spacer(),
                FluttermojiSaveWidget(
                  onTap: (){
                    Get.back();
                  },
                    child: _buildSaveWidget(context)),
              ],
            ),
            FluttermojiCustomizer(
              scaffoldHeight: 50.height,
              // scaffoldWidth: min(600, AppSizes.screenWidth * 0.85),
              autosave: false,

              theme: FluttermojiThemeData(
                iconColor: CupertinoColors.black,
                  scrollPhysics: BouncingScrollPhysics(),
                  labelTextStyle: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
                  selectedIconColor: CupertinoColors.activeBlue,
                  unselectedIconColor: Colors.black,
                  primaryBgColor: AppColors.WHITE_IVORY,
                  secondaryBgColor: AppColors.WHITE_IVORY,
                  selectedTileDecoration: BoxDecoration(border: Border.all(color: CupertinoColors.activeBlue,width: 4),borderRadius: BorderRadius.circular(15)),
                  boxDecoration: BoxDecoration(boxShadow: [BoxShadow()])),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSaveWidget(context){
    return   Container(
      margin: EdgeInsets.only(right: 10,bottom: 10),
        decoration: BoxDecoration(
            color: CupertinoColors.activeBlue,
            borderRadius: BorderRadius.circular(30)),
        padding: EdgeInsets.symmetric(vertical: 8,horizontal: 20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center,mainAxisAlignment: MainAxisAlignment.center,mainAxisSize: MainAxisSize.min,children: [Icon(Icons.emoji_emotions_outlined,color: Colors.white),SizedBox(width: 5),Text("Save",style: TextStyle(color: Colors.white),)]));
  }
}
