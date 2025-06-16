
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/custom_snack_bar.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/modules/dash_board_screen_module/dash_board_screen_controller.dart';
import 'package:smart_ring/app/routes/app_pages.dart';
import 'package:smart_ring/app/theme/app_colors.dart';
import 'package:smart_ring/app/utils/shared_preferences.dart';
import 'package:smart_ring/app/utils/strings.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../../app_widget/constants.dart';
import '../../../app_widget/radial_bar_chart.dart';
import '../../../theme/app_theme.dart';
import '../../edit_avtar_screen/edit_avtar_screen.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key,});
  DashBoardScreenController controller = Get.find<DashBoardScreenController>();
  BuildContext? context;
  @override
  Widget build(BuildContext context) {
    this.context = context;
    return Scaffold(
        backgroundColor: AppColors.WHITE_IVORY,
        body: Padding(
          padding: const EdgeInsets.only(left: 10,right: 10,top: 16),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment:
            CrossAxisAlignment.center,children: [
              _buildMainTitleWidget(title: AppStrings.fyfit),
              SizedBox(height: 20),
              _buildProfileEmoji(),
              SizedBox(height: 20),
              _buildProfileOptionCard(),
              SizedBox(height: 20),
              // _buildAddDeviceCard(),
              // SizedBox(height: 20),
              // _buildActivityCard(),
              11.kh
            ]),
          ),
        ));
  }

  Widget _buildProfileEmoji() {
    return  Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FluttermojiCircleAvatar(
            backgroundColor: AppColors.WHITE_LEVENDER,
            radius: 80,
          ),
          CupertinoButton(child: Container(
            decoration: BoxDecoration(
              color: CupertinoColors.activeBlue,
                borderRadius: BorderRadius.circular(30)),
              padding: EdgeInsets.symmetric(vertical: 8,horizontal: 20),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center,mainAxisAlignment: MainAxisAlignment.center,mainAxisSize: MainAxisSize.min,children: [Icon(Icons.edit,color: Colors.white),SizedBox(width: 5),Text("Customize",style: TextStyle(color: Colors.white),)])), onPressed: (){
            Navigator.push(context!,
                new MaterialPageRoute(builder: (context) => EditAvtarScreen()));
          })

        ],
      ),
    );
  }
  Widget _buildProfileOptionCard() {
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
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
              _buildTitleWidget(prefix: Icon(Icons.person,color: CupertinoColors .activeBlue),title: AppStrings.gender,desc: AppStrings.male),
              Obx(() => _buildTitleWidget(prefix: Icon(Icons.height_rounded,color: CupertinoColors.activeBlue),title: AppStrings.height,desc: "${controller.selectedHeight.value}-cm",onClick: (){showHeightPicker(context: context!);})),
              Obx(() => _buildTitleWidget(prefix: Icon(Icons.monitor_weight_rounded,color: CupertinoColors.activeBlue),title: AppStrings.weight,desc: "${controller.selectedWeight.value}-kg",onClick: (){showWeightPicker(context: context!);})),
              _buildTitleWidget(prefix: Icon(Icons.info_rounded,color: CupertinoColors.activeOrange),title: AppStrings.about,desc: "",dividerVisible: true),
              Obx(() => Visibility(
                visible: controller.bleService.deviceOnceConnected.value,
                child: _buildTitleWidget(prefix: Icon(Icons.fiber_smart_record_outlined, color: CupertinoColors.activeBlue),title: AppStrings.remmove_fyfit_ring,desc: "",dividerVisible: true,onClick: (){
                  showRemoveDeviceDialog();
                }),
              )),
              _buildTitleWidget(
                prefix: Icon(Icons.logout, color: CupertinoColors.destructiveRed),
                title: AppStrings.logout,
                desc: "",
                dividerVisible: true,
                onClick: () {
                  showLogOutDialog();
                },
              ),
              _buildTitleWidget(prefix: Icon(Icons.delete,color: CupertinoColors.destructiveRed),title: AppStrings.delete_account,desc: "",dividerVisible: true,onClick: (){
                showDeleteAccountDialog();
              }),
            ]),
          ),
    );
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
                  child: RadialBarChart()),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                _buildStepWidget(title:"Steps",icon: Icon(Icons.directions_walk_rounded,color: CupertinoColors.activeGreen),iconColor: CupertinoColors.activeGreen,desc:"/8000 steps"),
                _buildStepWidget(title:"Calories",icon: Icon(Icons.local_fire_department,color: CupertinoColors.destructiveRed),iconColor: CupertinoColors.destructiveRed,desc:"/2300 kCal"),
                _buildStepWidget(title:"Duration",icon: Icon(CupertinoIcons.clock_fill,color: Colors.purple),iconColor: Colors.purple,desc:"/30 min"),
              ])
            ]),
          ),
    );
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
              Text(AppStrings.add_device, style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16)),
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
  Widget _buildStepWidget({required String title,required Icon icon,required Color iconColor,required String desc}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title,style: TextStyle(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.bold)),
        Row(children: [icon,_buildDotText(textColor: iconColor)]),
        Text(desc,style: TextStyle(color: Colors.grey,fontSize: 12,fontWeight: FontWeight.normal)),
      ],
    );
  }
  Widget _buildDotText({required Color textColor}){
    return Text("--",style: TextStyle(color: textColor,fontSize: 20,fontWeight: FontWeight.w900,height: 0));
  }
  Widget _buildMainTitleWidget({required String title}) {
    return  Text(title, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 30));
  }
  Widget _buildTitleWidget({required Widget prefix,required String title,required String desc,bool dividerVisible = true,Function? onClick}) {
    return  Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            print("Row tapped");
            if (onClick != null) {
              onClick();
            }
          },
          child: Padding(
            padding:  EdgeInsets.symmetric(vertical: 1.height,horizontal: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                prefix,
                SizedBox(width: 10),
                Text(title, style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 18)),
                Spacer(),
                CupertinoButton(
                  onPressed: (){
                    if(onClick!=null){
                      onClick();
                    }
                  }, child: Text(desc, style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.normal, fontSize: 16))),
              ],
            ),
          ),
        ),
        Visibility(
          visible: dividerVisible,
            child: Divider(height: 1,color: Colors.grey))
      ],
    );
  }



  void showHeightPicker({required BuildContext context}) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SizedBox(
          height: 35.height,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: controller.selectedHeight.value - 100),
            itemExtent: 40,
            onSelectedItemChanged: (index) {
              Vibration.vibrate(duration: 25);
                controller.selectedHeight.value = 100 + index;
                AppPreference().setInt(value: controller.selectedHeight.value, key: AppPreference.KEY_SELECTED_HEIGHT);
            },
            children: List.generate(101, (index) {
              return Center(child: Text("${100 + index} cm"));
            }),
          ),
        );
      },
    );
  }

  void showWeightPicker({required BuildContext context}) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SizedBox(
          height: 35.height,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: controller.selectedWeight.value - 30),
            itemExtent: 40,
            onSelectedItemChanged: (index) {
              Vibration.vibrate(duration: 25);
              controller.selectedWeight.value = 30 + index;
              AppPreference().setInt(value: controller.selectedHeight.value, key: AppPreference.KEY_SELECTED_WEIGHT);

            },
            children: List.generate(121, (index) {
              return Center(child: Text("${30 + index} kg"));
            }),
          ),
        );
      },
    );
  }

  void showLogOutDialog() {
    showCupertinoModalPopup(
        context: Get.context!,
        barrierDismissible: true,
        builder: (BuildContext context) => CupertinoActionSheet(
            title: const Text('Logout Confirmation'),
            message: const Text('Are you sure you want to Logout your account?'),
            cancelButton: CupertinoActionSheetAction(
              child: const Text('Cancel',style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.black)),
              onPressed: () {
                Navigator.pop(context, '');
              },
            ),
            actions: [
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                child: const Text('Logout'),
                onPressed: () {
                  Navigator.pop(context, '');
                  controller.logoutUser(deleteUser: false);
                },
              )
            ]
        ));
  }
  void showDeleteAccountDialog() {
    showCupertinoModalPopup(
        context: Get.context!,
        barrierDismissible: true,
        builder: (BuildContext context) => CupertinoActionSheet(
            title: const Text('Delete Confirmation'),
            message: const Text('Are you sure you want to delete your account?'),
            cancelButton: CupertinoActionSheetAction(
              child: const Text('Cancel',style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.black)),
              onPressed: () {
                Navigator.pop(context, '');
              },
            ),
            actions: [
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                child: const Text('Delete'),
                onPressed: () {
                  Navigator.pop(context, '');
                  controller.logoutUser(deleteUser: true);
                },
              )
            ]
        ));
  }
  void showRemoveDeviceDialog() {
    showCupertinoModalPopup(
        context: Get.context!,
        barrierDismissible: true,
        builder: (BuildContext context) => CupertinoActionSheet(
            title: const Text('Remove FYFIT Ring'),
            message: const Text('Are You Sure You Want To Remove This Device ?'),
            cancelButton: CupertinoActionSheetAction(
              child: const Text('Cancel',style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal,color: Colors.black)),
              onPressed: () {
                Navigator.pop(context, '');
              },
            ),
            actions: [
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                child: const Text('Remove'),
                onPressed: () async{
                  Navigator.pop(context, '');
                  await controller.bleService.removeDevice();
                },
              )
            ]
        ));
  }
}
