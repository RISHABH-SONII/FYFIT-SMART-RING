import 'dart:async';
import 'dart:ffi';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_ring/app/app_widget/custom_snack_bar.dart';
import 'package:smart_ring/app/database_helper/database_helper.dart';
import 'package:smart_ring/app/database_helper/db_service.dart';
import 'package:smart_ring/app/utils/shared_preferences.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';
import 'package:smart_ring/app/utils/utils.dart';
import '../model/fitness_metrics_calculator.dart';

class BLEService extends GetxService {
  static const platform = MethodChannel('com.smartring.smartring/ble');

  // Observable state variables
  final RxBool isScanning = false.obs;
  final RxBool isConnected = false.obs;
  final RxBool measuringHeartRate = false.obs;
  final RxBool isBleServiceConnected = false.obs;
  final RxBool deviceOnceConnected = false.obs;
  final RxBool isAndroidBleServiceConnected = false.obs;
  final RxList<Map<String, dynamic>> discoveredDevices = <Map<String, dynamic>>[].obs;
  final RxString connectedDeviceMac = ''.obs;
  final RxString connectedDeviceName = ''.obs;
  final RxString lastUpdateTime = ''.obs;
  final RxString bleStatus = 'Disconnected'.obs;
  Timer? _timer;

  // Fitness metrics
  RxInt step = 0.obs;
  RxInt kCal = 0.obs;
  RxInt sleepTimeHours = 0.obs;
  RxInt sleepTimeMinutes = 0.obs;
  RxInt remainingSeconds = 0.obs;
  RxInt heartrate = 0.obs;
  RxDouble totalRunningTime = 0.0.obs;
  int totalRunningTimeInSeconds = 0;
  RxDouble distance = 0.0.obs;
  RxDouble stepPercentage = 5.0.obs;
  RxDouble caloriePercentage = 5.0.obs;
  RxDouble durationPercentage = 5.0.obs;
  RxInt battery = 0.obs;

  // Private variables
  bool _hasSkippedFirstNotConnected = false;
  final _dateFormatter = DateFormat('hh:mm a');

  @override
  void onInit() {
    super.onInit();
    getLastData();
    setupBLECallHandler();
    // insertlocalData();
  }

  // void insertlocalData() async {
  //   step.value = 2019;
  //   kCal.value = 65;
  //   totalRunningTime.value = 21.00; // in minutes
  //   totalRunningTimeInSeconds = 1260; // 21 minutes = 1260 seconds
  //
  //   // Persist values
  //   await AppPreference().setInt(value: step.value, key: AppPreference.KEY_STEPS);
  //   await AppPreference().setInt(value: kCal.value, key: AppPreference.KEY_CALORIES);
  //   await AppPreference().setInt(value: totalRunningTimeInSeconds, key: AppPreference.KEY_DURATION_IN_SECONDS);
  //   await AppPreference().setDouble(value: totalRunningTime.value, key: AppPreference.KEY_DURATION);
  //   await AppPreference().set(key: AppPreference.KEY_LAST_SYNC_TIMESTAMP, value: getCurrentTime());
  //
  //   // Update percentages and UI
  //   calculatePercentages();
  //
  //   // Insert into local database
  //   insertDataInDb();
  // }

  void setupBLECallHandler() {
    platform.setMethodCallHandler(_handlePlatformMethodCall);
  }

  Future<dynamic> _handlePlatformMethodCall(MethodCall call) async {
    final result = call.arguments as String;
    print("Method:: ${call.method} : result:: $result");

    switch (call.method) {
      case 'connectionResult':
        await _handleConnectionResult(result);
        break;
      case 'step':
        await _updateStepData(result);
        break;
      case 'heartRate':
        await _updateHeartRateData(result);
        break;
      case 'cal':
        await _updateCalorieData(result);
        break;
      case 'distance':
        _updateDistanceData(result);
        break;
      case 'cursleeptime':
        await _updateSleepTimeData(result);
        break;
      case 'totalrunningtime':
        await _updateRunningTimeData(result);
        break;
      case 'batery':
        await _updateBatteryData(result);
        break;
    }
    calculatePercentages();
    insertDataInDb();
  }

  Future<void> _handleConnectionResult(String result) async {
    print("_handleConnectionResult ${result}");

    if (result == "Device Connected") {
      print("_handleConnectionResult::: ${result}");
      showSnackbar("Connected", "Ring Connected");
      lastUpdateTime.value = getCurrentTime();
      Utils.closeLoader();

      AppPreference().setBool(key: AppPreference.KEY_BLE_CONNECTED, value: true);
      // AppPreference().set(key: AppPreference.KEY_BLE_MAC, value: connectedDeviceName.value),
      // AppPreference().set(key: AppPreference.KEY_BLE_NAME, value: connectedDeviceMac.value),


      isConnected.value = true;
      isBleServiceConnected.value = true;
      deviceOnceConnected.value = true;
      bleStatus.value = "Connected";
      if (heartrate.value == 0) {
        startHeartMeasure();
      }
    } else if (result == "Device Disconnected") {
      if (_hasSkippedFirstNotConnected) {
        bleStatus.value = "Disconnected";
        isBleServiceConnected.value = false;
        Utils.closeLoader();
      }
      _hasSkippedFirstNotConnected = true;
    }
  }

  Future<void> _updateStepData(String result) async {
    lastUpdateTime.value = getCurrentTime();
    print("current steps data: ${step.value}");
    await AppPreference().set(
        key: AppPreference.KEY_LAST_SYNC_TIMESTAMP, value: getCurrentTime());
    step.value = int.parse(result);
    await AppPreference()
        .setInt(value: step.value, key: AppPreference.KEY_STEPS);
  }

  Future<void> _updateHeartRateData(String result) async {
    heartrate.value = int.parse(result);
    print("HeartData:#${result}");
    // step.value = int.parse(result);
    await AppPreference()
        .setInt(value: heartrate.value, key: AppPreference.KEY_HEARTRATE);
  }

  Future<void> _updateCalorieData(String result) async {
    kCal.value = int.parse(result);
    await AppPreference()
        .setInt(value: kCal.value, key: AppPreference.KEY_CALORIES);
  }

  void _updateDistanceData(String result) {
    final dis = int.parse(result);
    distance.value = (dis / 1000.0);
  }

  Future<void> _updateSleepTimeData(String result) async {
    final sleepSeconds = int.parse(result);
    formatSleepTime(sleepSeconds);
    await AppPreference()
        .setInt(value: sleepSeconds, key: AppPreference.KEY_SLEEP_TIME);
  }

  Future<void> _updateRunningTimeData(String result) async {
    final seconds = int.parse(result);
    totalRunningTime.value = (seconds / 60);
    totalRunningTimeInSeconds = seconds;
    print("SECONDS : $seconds");
    await AppPreference().setInt(
        value: totalRunningTimeInSeconds,
        key: AppPreference.KEY_DURATION_IN_SECONDS);
    await AppPreference().setDouble(
        value: totalRunningTime.value, key: AppPreference.KEY_DURATION);
  }

  Future<void> _updateBatteryData(String result) async {
    battery.value = int.parse(result);
    await AppPreference()
        .setInt(value: battery.value, key: AppPreference.KEY_BATTERY);
  }

  void calculatePercentages() {
    final calculator = FitnessMetricsCalculator(
      dailyStepGoal: 4000,
      dailyCalorieGoal: 400,
      dailyDurationGoalMinutes: 30,
    );

    stepPercentage.value = calculator.calculateStepPercentage(step.value);
    caloriePercentage.value = calculator.calculateCaloriePercentage(kCal.value);
    durationPercentage.value =
        calculator.calculateDurationPercentage(totalRunningTime.value);
  }

  double calculateStepsPercentages({required int steps}) {
    final calculator = FitnessMetricsCalculator(
      dailyStepGoal: 4000,
      dailyCalorieGoal: 400,
      dailyDurationGoalMinutes: 30,
    );
    return stepPercentage.value = calculator.calculateStepPercentage(steps);
  }

  double calculateCaloriesPercentages({required int kCal}) {
    final calculator = FitnessMetricsCalculator(
      dailyStepGoal: 4000,
      dailyCalorieGoal: 400,
      dailyDurationGoalMinutes: 30,
    );
    return caloriePercentage.value =
        calculator.calculateCaloriePercentage(kCal);
  }

  double calculateDurationPercentages({required double totalRunningTime}) {
    final calculator = FitnessMetricsCalculator(
      dailyStepGoal: 4000,
      dailyCalorieGoal: 400,
      dailyDurationGoalMinutes: 30,
    );
    return durationPercentage.value =
        calculator.calculateDurationPercentage(totalRunningTime);
  }

  // Connect to a BLE device
  Future<void> connect(String deviceName, String macAddress) async {
    try {
      await platform.invokeMethod('connect', {
        'deviceName': deviceName,
        'macAddress': macAddress,
      });

      bleStatus.value = "Connecting";
      Utils.showLoader(message: "Connecting...");
      connectedDeviceName.value = deviceName;
      connectedDeviceMac.value = macAddress;
      await Future.delayed(Duration(minutes: 3));
      Utils.closeLoader();
      if (!isConnected.value) {
        showSnackbar("Connection Failed", "Please try again");
      }
    } on PlatformException catch (e) {
      bleStatus.value = "Disconnected";
      print('Failed to connect: ${e.message}');
    }
  }

  // Disconnect from current device
  Future<void> disconnect() async {
    try {
      connectedDeviceName.value = '';
      connectedDeviceMac.value = '';
      isConnected.value = false;
      isBleServiceConnected.value = false;
      await platform.invokeMethod('disconnectBt');
    } on PlatformException catch (e) {
      print("disconnect method exception block excecuted");
      print('Failed to disconnect: ${e.message}');
    }
  }

  Future<void> getLastData() async {
    deviceOnceConnected.value =
    await AppPreference().getBool(key: AppPreference.KEY_BLE_CONNECTED);
    if (deviceOnceConnected.value) {
      step.value = await AppPreference().getInt(key: AppPreference.KEY_STEPS);
      kCal.value =
      await AppPreference().getInt(key: AppPreference.KEY_CALORIES);
      totalRunningTime.value =
      await AppPreference().getDouble(key: AppPreference.KEY_DURATION);
      battery.value =
      await AppPreference().getInt(key: AppPreference.KEY_BATTERY);
      heartrate.value =
      await AppPreference().getInt(key: AppPreference.KEY_HEARTRATE);

      lastUpdateTime.value =
      await AppPreference().get(key: AppPreference.KEY_LAST_SYNC_TIMESTAMP);
      formatSleepTime(
          await AppPreference().getInt(key: AppPreference.KEY_SLEEP_TIME));
      calculatePercentages();
    }
  }

  String getCurrentTime() {
    return _dateFormatter.format(DateTime.now());
  }

  String formatSleepTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    sleepTimeHours.value = hours;
    sleepTimeMinutes.value = minutes;
    return '${hours}h ${minutes}m';
  }

  Future<void> removeDevice() async {
    Utils.showLoader(message: "Removing..");
    deviceOnceConnected.value = false;
    bleStatus.value = "Disconnected";
    deviceOnceConnected.value = false;
    isAndroidBleServiceConnected.value = false;
    await Future.wait([
      AppPreference.remove(key: AppPreference.KEY_BLE_MAC),
      AppPreference.remove(key: AppPreference.KEY_BLE_CONNECTED),
      AppPreference.remove(key: AppPreference.KEY_BLE_NAME),
      AppPreference.remove(key: AppPreference.KEY_STEPS),
      AppPreference.remove(key: AppPreference.KEY_BATTERY),
      AppPreference.remove(key: AppPreference.KEY_CALORIES),
      AppPreference.remove(key: AppPreference.KEY_DURATION),
      AppPreference.remove(key: AppPreference.KEY_LAST_SYNC_TIMESTAMP),
      AppPreference.remove(key: AppPreference.KEY_SLEEP_TIME),
    ]);
    Utils.closeLoader();
    await disconnect();
  }

  void startHeartMeasure() {
    remainingSeconds.value = 30;
    measuringHeartRate.value = true;
    platform.invokeMethod("heartRateMode");
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      remainingSeconds.value--;
      if (remainingSeconds.value <= 0) {
        if (_timer != null) {
          measuringHeartRate.value = false;
          _timer!.cancel();
        }
      }
    });
  }

  bool _isInserting = false;

  Future<void> insertDataInDb() async {
    if (_isInserting) return;
    _isInserting = true;

    try {
      print("Called insertData In DB");
      final userId = await UserPref().getUserID();
      if (userId == null) return;

      final epoch = Utils.getTodayEpochTimestamp();

      final dbHelper = DatabaseHelper.instance;

      // Fetch existing activities for user
      final existingActivities = await DbService.getAllActivitiesForUser(userId);

      // Delete oldest if more than or equal to 7
      if (existingActivities.length >= 7) {
        final oldestEpoch = existingActivities.first[DatabaseHelper.columnEpoch] as int;
        await DbService.deleteOldestActivity(userId, oldestEpoch);
      }

      // Check if activity for today epoch exists
      final existingActivity = await DbService.getActivityForEpoch(userId, epoch);

      final activityRow = {
        DatabaseHelper.columnUserId: userId,
        DatabaseHelper.columnSteps: step.value,
        DatabaseHelper.columnCalories: kCal.value,
        DatabaseHelper.columnDuration: totalRunningTimeInSeconds,
        DatabaseHelper.columnEpoch: epoch,
      };

      if (existingActivity.isNotEmpty) {
        await DbService.updateActivity(userId, epoch, activityRow);
      } else {
        await DbService.insertActivity(activityRow);
      }
    } catch (e, st) {
      print("insertDataInDb error: $e\n$st");
    } finally {
      _isInserting = false;
    }
  }

}

