import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_ring/app/app_service/ble_service.dart';

import '../../app_widget/custom_snack_bar.dart';
import '../../routes/app_pages.dart';

class BLEScreenController extends GetxController {

  BLEService bleService = Get.find<BLEService>();
  final RxBool isScanning = false.obs;
  final RxList<ScanResult> discoveredDevices = <ScanResult>[].obs;
  Timer? _scanTimer;

  @override
  void onInit() {
    super.onInit();
    requestPermissions().then((_) {
      startScan();
    });
  }
  @override
  void onClose() {
    _scanTimer?.cancel();
    super.onClose();
  }
  Future<void> requestPermissions() async {
    await [
      Permission.location,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();
  }

  void startScan() {
    isScanning.value = true;
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 5)).then((_) {
      FlutterBluePlus.scanResults.listen((results) {
        for (var scanResult in results) {
          final device = scanResult.device;
          final name = device.platformName;
          final isValidDevice = name.isNotEmpty &&
              !discoveredDevices.any((d) => d.device.remoteId == device.remoteId);
          if (isValidDevice) {
            discoveredDevices.add(scanResult);
          }
        }
      });
    }).whenComplete(() {
      startPeriodicScan();
      isScanning.value = false;
    });
  }

  void stopScan() {
    FlutterBluePlus.stopScan();
    isScanning.value = false;
    _scanTimer?.cancel();
  }

  void startPeriodicScan() {
    _scanTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!isScanning.value) {
        startScan();
      }
    });
  }




}
