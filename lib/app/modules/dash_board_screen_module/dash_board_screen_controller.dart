import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_service/service_manager.dart';
import 'package:smart_ring/app/utils/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_service/ble_service.dart';
import '../../app_widget/custom_snack_bar.dart';
import '../../routes/app_pages.dart';
import '../../utils/firebase_utils.dart';
import '../../utils/user_preferences.dart';


class DashBoardScreenController extends GetxController{
  ServiceManager serviceManager = Get.find<ServiceManager>();
  BLEService bleService = Get.find<BLEService>();
  RxInt currentIndex = 0.obs;
  final PageController mPageController = PageController();
  RxInt selectedHeight = 170.obs;
  RxInt selectedWeight = 65.obs;
  Timer? _autoSlideTimer;


  //Product Screen
  PageController pageController = PageController();
  RxInt currentPage = 0.obs;
  List<Map<String, dynamic>> featuredAds = [];
  List<Map<String, dynamic>> recommendedProducts = [];
  @override
  void onInit() {
    super.onInit();
    getDataFromPref();
    fetchFeaturedAds();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startAutoSlide();
    });
  }

  @override
  void onClose() {
    // Cancel the timer when the controller is disposed
    _autoSlideTimer?.cancel();
    pageController.dispose();
    mPageController.dispose();
    super.onClose();
  }

  void startAutoSlide() {
    // Cancel any existing timer
    _autoSlideTimer?.cancel();

    // Start a new timer
    _autoSlideTimer = Timer.periodic(Duration(seconds: 4), (timer) {
      if (!pageController.hasClients) return;

      final nextPage = (currentPage.value + 1) % featuredAds.length;
      pageController.animateToPage(
        nextPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      ).then((_) {
        currentPage.value = nextPage;
      });
    });
  }


  Future<void> fetchFeaturedAds() async {
    featuredAds = await getFeaturedAds("featuredAds");
    recommendedProducts = await getFeaturedAds("recommendedProducts");
  }

  void getDataFromPref() async{
    int savedHeight = await AppPreference().getInt(key: AppPreference.KEY_SELECTED_HEIGHT);
    selectedHeight.value = savedHeight == 0 ?170:savedHeight;
    int savedWeight = await AppPreference().getInt(key: AppPreference.KEY_SELECTED_WEIGHT);
    selectedWeight.value = savedWeight==0?65:savedWeight;
  }

  void openInChrome(String query) async {
    final url = Uri.parse("https://www.google.com/search?q=${Uri.encodeComponent(query)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication, // Opens in Chrome if available
      );
    } else {
      throw 'Could not launch $url';
    }
  }

  void animateToPage(int page) {
    mPageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 1),
      curve: Curves.decelerate,
    );
  }

  Color getColorFromName(String name) {
    switch (name) {
      case 'orange':
        return Colors.orange;
      case 'green':
        return Colors.green;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }


  Future<void> logoutUser({bool deleteUser = false}) async {
    bleService.removeDevice();
    try {
      // Clear preferences or local storage first
      await UserPref().deleteUserDetails();
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
      if (FirebaseAuth.instance.currentUser == null) {
        print('User successfully logged out');
        // Navigate to login screen
        showSnackbar('Logged-out', 'Logout successfully');
        if(deleteUser){
          deleteUserAccount();
        }else{
          Get.offAllNamed(Routes.LOGIN_SCREEN);
        }
      } else {
        print('Logout failed');
      }
    } catch (e) {
      print('Error during logout: $e');
      showSnackbar('Logout Error', 'Failed to logout: ${e.toString()}');
    }
  }

  Future<void> deleteUserAccount() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        print("enter into deletion function");
        await user.delete();
        // await FirebaseAuth.instance.currentUser?.delete();
        // Optionally: sign out or redirect
        await UserPref().setUserEmail("");
        await UserPref().setUserPass("");
        await UserPref.setToken("");
        await FirebaseAuth.instance.signOut();
        Get.offAllNamed(Routes.LOGIN_SCREEN); // Navigate to login screen
        showSnackbar("Success", "Account deleted successfully");
      } else {
        showSnackbar("Error", "No user is currently signed in");
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        showSnackbar("Error", "Please log in again to delete your account.");
        // Optionally redirect to login and re-authenticate
      } else {
        showSnackbar("Error", e.message ?? "Something went wrong");
      }
    } catch (e) {
      showSnackbar("Error", "An unexpected error occurred");
    }
  }
}
