import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/routes/app_pages.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

class BLESplashScreenPage extends StatelessWidget {
  const BLESplashScreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_IVORY,
      appBar: AppBar(
        surfaceTintColor: CupertinoColors.activeBlue,
        backgroundColor: AppColors.WHITE_PEARL,
        elevation: 5,
        title: const Text(
          'Add Device',
          style: TextStyle(fontSize: 19),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        // padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAddButtonWidget(),
            5.kh,
            _buildContentWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButtonWidget(){
    return CupertinoButton(
      onPressed: () {
        Get.toNamed(Routes.B_L_E_SCREEN);
      },
      child: Center(
        child: Column(
          children: [
            5.kh,
            _addIcon(),
            1.5.kh,
            Text("Add Your FYFIT Ring",style: TextStyle(color: Colors.black, fontWeight: FontWeight.normal, fontSize: 16)),
          ],
        ),
      ),
    );
  }
  
  Widget _addIcon(){
    return Container(
      padding: EdgeInsets.all(50),
      decoration: BoxDecoration(
          color: CupertinoColors.activeBlue,
          borderRadius: BorderRadius.circular(20)
      ),
      child: Icon(Icons.add,size: 50,color: AppColors.WHITE_IVORY),
    );
  }
  Widget _buildContentWidget(){
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Device Binding Requirements",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          2.kh,
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.battery_charging_full, color: Colors.green),
            title: Text("Ensure device is powered on and charging."),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.bluetooth, color: Colors.blue),
            title: Text("Ensure phone Bluetooth is turned on."),
          ),
        ],
      ),
    );
  }
}
