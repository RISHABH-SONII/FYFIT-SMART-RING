import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_service/service_manager.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import '../../../app_widget/constants.dart';
import '../../../app_widget/radial_bar_chart.dart';
import '../../../app_widget/workout_record_card.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/strings.dart';
import '../dash_board_screen_controller.dart';

class History extends StatelessWidget {
   History({super.key});
  DashBoardScreenController controller = Get.find<DashBoardScreenController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.WHITE_IVORY,
        body: Padding(
          padding: const EdgeInsets.only(left: 16,right: 16,top: 16),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment:
            CrossAxisAlignment.start,children: [
              _buildActivityCard(),
              SizedBox(height: 20),
              _buildWorkOutCard(),
              11.kh
            ]),
          ),
        ));
  }

  Widget _buildActivityCard() {
    return  Card(
      elevation: 5,
      clipBehavior: Clip.hardEdge,
      color: AppColors.WHITE_PEARL,
      surfaceTintColor: CupertinoColors.lightBackgroundGray,
      shadowColor: CupertinoColors.lightBackgroundGray,
      borderOnForeground: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25), // Change the radius as needed
      ),
      child: Container(
        decoration: BoxDecoration(
            color: AppColors.WHITE_PEARL,
            borderRadius: BorderRadius.circular(25),
            boxShadow: shadow),
        padding: const EdgeInsets.all(20),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
          Align(
            alignment: Alignment.centerLeft,
              child: Text(AppStrings.last_7_days, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18))),
          SizedBox(height: 20),
          _buildHistoryListWidget(),
          SizedBox(
              height: 150,
              child: RadialBarChart(steps:controller.bleService.stepPercentage.value,calories:controller.bleService.caloriePercentage.value,duration:controller.bleService.durationPercentage.value)),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
            _buildStepWidget(title:"Steps",value: controller.bleService.step.value.toString(),icon: Icon(Icons.directions_walk_rounded,color: CupertinoColors.activeGreen),iconColor: CupertinoColors.activeGreen,desc:"/${controller.bleService.step.value.toString()} steps"),
            _buildStepWidget(title:"Calories",value:controller.bleService.kCal.value.toString(),icon: Icon(Icons.local_fire_department,color: CupertinoColors.destructiveRed),iconColor: CupertinoColors.destructiveRed,desc:"/${controller.bleService.kCal.value.toString()} kCal"),
            _buildStepWidget(title:"Duration",value:controller.bleService.totalRunningTime.value.toStringAsFixed(2).toString(),icon: Icon(CupertinoIcons.clock_fill,color: Colors.purple),iconColor: Colors.purple,desc:"/${controller.bleService.totalRunningTime.value.toStringAsFixed(2)} min"),
          ])
        ]),
      ),
    );
  }
   Widget _buildWorkOutCard() {
     return  Obx(() => WorkoutRecordCard(formattedDateTime: controller.serviceManager.formattedDateTime.value));
   }


  Widget _buildStepWidget({required String title,required String value,required Icon icon,required Color iconColor,required String desc}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title,style: TextStyle(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.bold)),
        Row(children: [icon,_buildDotText(textColor: iconColor,value:value)]),
        Text(desc,style: TextStyle(color: Colors.grey,fontSize: 12,fontWeight: FontWeight.normal)),
      ],
    );
  }
  Widget _buildDotText({required Color textColor,required String value}){
    return Text(value.isNotEmpty?value:"--",style: TextStyle(color: textColor,fontSize: 20,fontWeight: FontWeight.w900,height: 0));
  }
  Widget _buildHistoryListWidget(){
    double screenWidth = AppSizes.screenWidth;
    double horizontalPadding = 36 * 2;
    double itemWidth = (screenWidth - horizontalPadding) / 7;
    final List<DailyActivity> history = controller.serviceManager.last7DaysActivity;

    return SizedBox(
      height: 7.height,
      child: ListView.builder(
        itemCount: history.length,
        physics: NeverScrollableScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final day = history[index];
          print("historyhistory ${jsonEncode(day)}");
          return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(day.dayLabel,style:TextStyle(color:Colors.grey,fontSize:14,fontWeight:FontWeight.bold,height:1)),
            SizedBox(
              height: 5.height,
                width: itemWidth,
                child: RadialBarChart(gap:8,innerRadius:15,radius:110,steps:controller.bleService.calculateStepsPercentages(steps: day.steps.round()),calories:controller.bleService.calculateCaloriesPercentages(kCal: day.calories.round()),duration:controller.bleService.calculateDurationPercentages(totalRunningTime: day.duration))
            ),
          ],
        );
      },),
    );
  }
}
