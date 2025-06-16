import 'package:shared_preferences/shared_preferences.dart';

class UserPref {
  static const _tokenKey = 'auth_token';
  Future saveUserId(String userID) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = await prefs.setString("userID", userID);
    return writeData;
  }

  Future getUserID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = prefs.getString("userID");
    return writeData ?? "";
  }

  Future setUserEmail(String userID) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = await prefs.setString("userEmail", userID);
    return writeData;
  }

  Future getUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = prefs.getString("userEmail");
    return writeData ?? "";
  }

  Future setUserPass(String userID) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = await prefs.setString("userPass", userID);
    return writeData;
  }

  Future getUserPass() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = prefs.getString("userPass");
    return writeData ?? "";
  }

  Future setRememberMe(bool rememberMe) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = await prefs.setBool("rememberMe", rememberMe);
    return writeData;
  }

  Future getRememberMe() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = prefs.getBool("rememberMe");
    return writeData ?? false;
  }

  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey)??"";
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future deleteUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var status = await prefs.clear();
    print('User Preferences Deleted :  $status');
    return status;
  }

  Future saveAttendanceState(bool isOdd) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = await prefs.setBool("attendanceState", isOdd);
    return writeData;
  }

  // Retrieve the saved attendance state
  Future<bool> getSavedAttendanceState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var writeData = prefs.getBool("attendanceState");
    return writeData ?? true; // Default to true (Check-In)
  }
}
