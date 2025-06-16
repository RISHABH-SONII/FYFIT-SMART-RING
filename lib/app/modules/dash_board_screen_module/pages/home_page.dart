
import 'package:based_battery_indicator/based_battery_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/extension/widget_extension.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/dash_board_screen_controller.dart';
import 'package:smart_ring/app/routes/app_pages.dart';
import 'package:smart_ring/app/theme/app_colors.dart';
import 'package:smart_ring/app/utils/strings.dart';
import '../../../app_widget/constants.dart';
import '../../../app_widget/heart_rate_card.dart';
import '../../../app_widget/radial_bar_chart.dart';
import '../../../app_widget/sleep_graph_widget.dart';
import '../../../app_widget/workout_record_card.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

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
              _buildDateWidget(),
              SizedBox(height: 10),
              _buildGreetingWidget(),
              SizedBox(height: 20),
              _buildDeviceStatusWidget(),
              SizedBox(height: 20),
              _buildActivityCard(),
              SizedBox(height: 20),
              _buildSleepCard(),
             // SizedBox(height: 20),
             // _buildWorkOutCard(),
              Obx(() => HeartRateCard(heartRate: controller.bleService.heartrate.value,isAnimating: controller.bleService.measuringHeartRate.value,remainingSeconds: controller.bleService.remainingSeconds.value,onPressedMeasure: (){
                controller.bleService.startHeartMeasure();
              })),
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
              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Icon(Icons.snowshoeing_rounded, color: CupertinoColors.activeGreen,size: 30),
                SizedBox(width: 10),
                Text(AppStrings.activity, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
              ]),
              SizedBox(
                height: 150,
                  child:Obx(() =>  RadialBarChart(steps:controller.bleService.stepPercentage.value,calories:controller.bleService.caloriePercentage.value,duration:controller.bleService.durationPercentage.value))),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                Obx(() => _buildStepWidget(title:"Steps",value: controller.bleService.step.value.toString(),icon: Icon(Icons.directions_walk_rounded,color: CupertinoColors.activeGreen),iconColor: CupertinoColors.activeGreen,desc:"/${controller.bleService.step.value} steps")),
                Obx(() => _buildStepWidget(title:"Calories",value:controller.bleService.kCal.value.toString(),icon: Icon(Icons.local_fire_department,color: CupertinoColors.destructiveRed),iconColor: CupertinoColors.destructiveRed,desc:"/${controller.bleService.kCal.value} kCal")),
                Obx(() => _buildStepWidget(title:"Duration",value:controller.bleService.totalRunningTime.value.toStringAsFixed(2).toString(),icon: Icon(CupertinoIcons.clock_fill,color: Colors.purple),iconColor: Colors.purple,desc:"/${controller.bleService.totalRunningTime.value.toStringAsFixed(2)} min")),
              ])
            ]),
          ),
    );
  }
  Widget _buildWorkOutCard() {
    return  Obx(() => WorkoutRecordCard(formattedDateTime: controller.serviceManager.formattedDateTime.value));
  }
  Widget _buildSleepCard() {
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
              Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Icon(CupertinoIcons.moon_zzz_fill, color: Colors.purple,size: 30),
                SizedBox(width: 10),
                Text(AppStrings.sleep, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
                Spacer(),
                Obx(() => _buildDotText(textColor: Colors.purple,value:controller.bleService.sleepTimeHours.value==0?"":controller.bleService.sleepTimeHours.value.toString())),
                _buildSingleLatterText(text:":H "),
                Obx(() => _buildDotText(textColor: Colors.purple,value:controller.bleService.sleepTimeMinutes.value==0?"":controller.bleService.sleepTimeMinutes.value.toString())),
                _buildSingleLatterText(text:":M "),
              ]),
             // _buildNoSleepDataWidget()
              Obx(() => SleepGraphWidget(sleepHours:controller.bleService.sleepTimeHours.value ,sleepMinutes: controller.bleService.sleepTimeMinutes.value)),
            ]),
          ),
    );
  }
  Widget _buildDeviceStatusWidget() {
    return Obx(() => controller.bleService.isConnected.value || controller.bleService.deviceOnceConnected.value?_buildConnectedDeviceViewWidget():_buildAddDeviceCard());
  }
  Widget _buildConnectedDeviceViewWidget() {
    return Card(
        elevation: 5,
        clipBehavior: Clip.hardEdge,
        color: AppColors.WHITE_PEARL,
        surfaceTintColor: CupertinoColors.activeBlue,
        shadowColor: CupertinoColors.activeBlue,
        borderOnForeground: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25), // Change the radius as needed
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 10, right: 10, left: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset("assets/images/ringImage2.png",height: 100,width: 100,fit:BoxFit.contain),
              Column(
                  mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(height: 10,),
                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  SizedBox(width: 5),
                  Obx(() => Text(controller.bleService.isConnected.value?"Ring Connected":"Ring Disconnected", style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16))),
                ]),
                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  SizedBox(width: 5),
                  Text("Battery: ${controller.bleService.battery.value}%", style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16)),
                  SizedBox(width: 5),
                  Obx(() => BasedBatteryIndicator(
                    status: BasedBatteryStatus(
                      value: controller.bleService.battery.value,
                      type: BasedBatteryStatusType.normal),
                    trackHeight: 12,
                    trackAspectRatio: 2.0,
                    curve: Curves.ease,
                    duration: const Duration(seconds:1),
                  )),
                ]),
                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  SizedBox(width: 5),
                  Text("Version: V186", style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16)),
                ]),
                SizedBox(height: 12),
              ]),
            ],
          ),
        ));
  }

  Widget _buildAddDeviceCard() {
    return Card(
        elevation: 5,
        clipBehavior: Clip.hardEdge,
        color: AppColors.WHITE_PEARL,
        surfaceTintColor: CupertinoColors.activeBlue,
        shadowColor: CupertinoColors.activeBlue,
        borderOnForeground: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25), // Change the radius as needed
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10, right: 10, left: 10),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              Icon(Icons.fiber_smart_record_outlined, color: CupertinoColors.activeBlue),
              SizedBox(width: 10),
              Expanded(child: Text(AppStrings.add_device, style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16,overflow: TextOverflow.ellipsis),maxLines: 2,)),
            ]),
            SizedBox(height: 12),
            _buildAddButtonWidget()
          ]),
        ));
  }
  Widget _buildAddButtonWidget() {
    return CupertinoButton(
      padding: EdgeInsets.zero,
        onPressed: (){
        Get.toNamed(Routes.B_L_E_SPLASH_SCREEN);
        },
        child: Container(padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: CupertinoColors.activeBlue), child: Text(AppStrings.add_a_device, style: TextStyle(color: AppColors.WHITE_PEARL, fontWeight: FontWeight.bold, fontSize: 14))));
  }
  Widget _buildNoSleepDataWidget() {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 8.height),
      child: Row(mainAxisAlignment: MainAxisAlignment.center,children: [
        Icon(Icons.mood_bad_rounded,color: Colors.grey),
        Text(AppStrings.no_sleep_information,style: TextStyle(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.bold)),

      ]),
    );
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
    return Text(value.isNotEmpty?value:"--",style: TextStyle(color: textColor,fontSize: 18,fontWeight: FontWeight.w900,height: 0));
  }
  Widget _buildSingleLatterText({required String text}){
    return Text(text,style: TextStyle(color: Colors.black,fontSize: 16,fontWeight: FontWeight.bold,height: 0));
  }
  Widget _buildDateWidget() {
    return Obx(() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(controller.serviceManager.formattedDate.value, style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 20)),
        Visibility(
          visible: controller.bleService.lastUpdateTime.value.isNotEmpty,
            child: Text(" Last Sync: ${controller.bleService.lastUpdateTime.value}", style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 20))),
      ],
    ));
  }
  Widget _buildGreetingWidget() {
    return Obx(() => Text(controller.serviceManager.greeting.value, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 40, letterSpacing: 0, height: 1)));
  }
}
