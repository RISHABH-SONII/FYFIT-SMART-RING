import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/common_button.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/modules/b_l_e_screen_module/b_l_e_screen_controller.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

import '../../routes/app_pages.dart';

class BLEScreenPage extends StatelessWidget {
  final BLEScreenController controller = Get.put(BLEScreenController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.WHITE_IVORY,
        appBar: AppBar(
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
              onPressed: (){
              Get.back();
              },
              child: Icon(Icons.arrow_back_rounded,color: Colors.black)),
          surfaceTintColor: CupertinoColors.activeBlue,
          backgroundColor: AppColors.WHITE_PEARL,
          elevation: 5,
          title: const Text(
            'Nearby BLE Devices',
            style: TextStyle(fontSize: 19),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              2.5.kh,
              Stack(
                alignment: Alignment.center,
                children: const [
                  SpinKitRipple(
                    color: CupertinoColors.activeBlue,
                    size: 200.0,
                  ),
                  Icon(Icons.bluetooth, size: 50, color: CupertinoColors.activeBlue),
                ],
              ),
              Obx(() {
                if (controller.discoveredDevices.isEmpty &&
                    !controller.isScanning.value) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.bluetooth_disabled,
                            size: 60, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No BLE devices found",
                            style: TextStyle(fontSize: 16)),
                        Text("Make sure Bluetooth is ON and device is nearby",
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(12),
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: controller.discoveredDevices.length,
                  itemBuilder: (context, index) {
                    final result = controller.discoveredDevices[index];
                    final name = result.device.platformName.isNotEmpty
                        ? result.device.platformName
                        : 'Unknown Device';
                    final id = result.device.remoteId;
                    final rssi = result.rssi;
                    return Card(
                      elevation: 5,
                      clipBehavior: Clip.hardEdge,
                      color: AppColors.WHITE_PEARL,
                      surfaceTintColor: CupertinoColors.activeBlue,
                      shadowColor: CupertinoColors.activeBlue,
                      borderOnForeground: false,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        leading: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: CupertinoColors.activeBlue,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Icon(
                            Icons.bluetooth,
                            color: AppColors.WHITE_IVORY,
                            size: 25,
                          ),
                        ),
                        title: Text(name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ID: $id'),
                            Text('Signal Strength: $rssi dBm'),
                          ],
                        ),
                        trailing: SizedBox(
                          width: 100,
                          child: CommonButton(
                          onPressed: (){
                           // controller.connect();
                            controller.bleService.connect(
                              result.device.platformName,
                              result.device.remoteId.str,
                            );
                            Get.offAllNamed(Routes.DASH_BOARD_SCREEN);
                          },btnText: "Connect"),
                        ),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
