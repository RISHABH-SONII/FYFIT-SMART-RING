import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_ring/app/database_helper/db_service.dart';
import 'package:smart_ring/app/utils/shared_preferences.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';

class ServiceManager extends GetxService{
  RxString formattedDate = ''.obs;
  RxString formattedDateTime = ''.obs;
  RxString greeting = ''.obs;
  RxList<DailyActivity> last7DaysActivity = <DailyActivity>[].obs;
  RxString userId = ''.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    updateDateAndGreeting();
    populateLast7DaysActivity();
    seedFeaturedAds();
  }
  void updateDateAndGreeting() async{
    userId.value = await UserPref().getUserID();
    DateTime now = DateTime.now();
    formattedDate.value = DateFormat('dd MMM, E').format(now);
    final DateFormat formatter = DateFormat('d MMM. y, EEE, h:mm a');
    formattedDateTime.value =  formatter.format(now).toString();
    int hour = now.hour;
    if (hour >= 5 && hour < 12) {
      greeting.value = "GOOD\nMORNING!";
    } else if (hour >= 12 && hour < 17) {
      greeting.value = "GOOD\nAFTERNOON!";
    } else if (hour >= 17 && hour < 21) {
      greeting.value = "GOOD\nEVENING!";
    } else {
      greeting.value = "GOOD\nNIGHT!";
    }
  }
  Future<void> seedFeaturedAds() async {
    String token = await UserPref.getToken();
    if(token==""){
      return;
    }
    final collection = FirebaseFirestore.instance.collection('featuredAds');
    try {
      final snapshot = await collection.get();

      for (var doc in snapshot.docs) {
        print('Document ID: ${doc.id}');
        print('Data: ${doc.data()}');
      }
    } catch (e) {
      print('Error fetching featuredAds: $e');
    }

  }
  Future<void> populateLast7DaysActivity() async {



    final now = DateTime.now();
    final formatter = DateFormat('E');

    List<DailyActivity> tempList = [];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      final epochStart = (dayStart.millisecondsSinceEpoch / 1000).round();

      final result = await DbService.getActivityForEpoch(userId.value, epochStart);

      final steps = result.isNotEmpty ? (result.first['STEPS'] ?? 0).toDouble() : 0.0;
      final calories = result.isNotEmpty ? (result.first['CALORIES'] ?? 0).toDouble() : 0.0;
      final duration = result.isNotEmpty ? (result.first['DURATION'] ?? 0).toDouble() : 0.0;

      tempList.add(DailyActivity(
        dayLabel: formatter.format(date),
        date: date,
        steps: steps,
        calories: calories,
        duration: duration,
      ));
    }

    last7DaysActivity.value = tempList;
  }
}

class DailyActivity {
  final String dayLabel; // e.g., "Mon"
  final DateTime date;
  final double steps;
  final double calories;
  final double duration;

  DailyActivity({
    required this.dayLabel,
    required this.date,
    required this.steps,
    required this.calories,
    required this.duration,
  });

  // Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'dayLabel': dayLabel,
      'date': date.toIso8601String(), // store date as ISO string
      'steps': steps,
      'calories': calories,
      'duration': duration,
    };
  }

  // Create object from JSON
  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      dayLabel: json['dayLabel'],
      date: DateTime.parse(json['date']),
      steps: (json['steps'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
    );
  }
}
