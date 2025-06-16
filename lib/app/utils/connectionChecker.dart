import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class MyFunctions {
  static Future<bool> isConnected() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return false;
    }

    // Check actual internet access by pinging Google
    try {
      final result = await InternetAddress.lookup('example.com'); // or google.com
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
