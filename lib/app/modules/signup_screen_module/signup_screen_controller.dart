import 'package:flutter/material.dart';
import 'package:flutter_rounded_date_picker/flutter_rounded_date_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_ring/app/app_widget/custom_snack_bar.dart';
import 'package:smart_ring/app/theme/app_colors.dart';
import 'package:smart_ring/app/utils/connectionChecker.dart';
import 'package:smart_ring/app/utils/firebase_utils.dart';

class SignUpScreenController extends GetxController {
  TextEditingController userNameController = TextEditingController();
  TextEditingController userEmailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  var showLoader = false.obs;
  var showPassword = true.obs;
  var rememberMe = false.obs;
  var isEmailValid = false.obs;
  var emailError = RxString('');
  var passwordError = RxString('');

  // Regular expression for email validation
  final RegExp _emailRegExp = RegExp(
    r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
  );

  bool isValidEmail(String email) {
    return _emailRegExp.hasMatch(email);
  }

  Future<void> verifyAndSignUp() async {
    if (userNameController.text.isEmpty) {
      print("Line : 31");
      showSnackbar("Name is required!!", "Field can't be empty");
    } else if (userEmailController.text.isEmpty) {
      print("Line : 34");
      showSnackbar("Email is Required!!", "Field can't be empty");
    } else if (!isValidEmail(userEmailController.text)) {
      print("Line : 37");
      showSnackbar("Invalid Email!!", "Enter valid email");
    } else if (passwordController.text.isEmpty) {
      showSnackbar("Password is Required!!", "Field can't be empty");
    } else if (passwordController.text.length < 8) {
      showSnackbar(
          "Invalid password!!", "Minimum password length is 8 characters");
    } else if (ageController.text.isEmpty) {
      showSnackbar("Age is Required!!", "Please enter your age");
    } else if (mobileNoController.text.isEmpty) {
      showSnackbar("Mobile no. is Required!!", "Please enter your mobile no.");
    } else {
      bool hasConnection = await MyFunctions.isConnected();
      if (!hasConnection) {
        showSnackbar("No Internet!!", "Check your connection and try again");
      } else {
        // Get.toNamed(Routes.homePage);
        showLoader.value = true;
        signUp(
          userNameController.text,
          userEmailController.text,
          mobileNoController.text,
          ageController.text,
          passwordController.text,
        );
      }
    }
  }

  Future<void> signUp(String userName, String userEmail,
      String mobileNoController, String age, String password) async {
    await signUpWithEmailPassword(
        userName, userEmail, mobileNoController, age, password);
    showLoader.value = false;
  }

  void changeShowPasswordStatus() {
    showPassword.value = !showPassword.value;
  }

  Future<void> selectCustomDate(BuildContext context) async {
    DateTime? pickedDate = await showRoundedDatePicker(
      height: 350,
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 100),
      lastDate: DateTime.now(),
      borderRadius: 16,
      textNegativeButton: "Cancel",
      textPositiveButton: "Confirm",
      // textActionButton: "Today",
      styleDatePicker: MaterialRoundedDatePickerStyle(
        backgroundPicker: AppColors.GREY,
        backgroundHeader: AppColors.WHITE_IVORY,
        backgroundActionBar: AppColors.GREY_LIGHT,
        textStyleButtonNegative: TextStyle(color: AppColors.black_light,fontWeight: FontWeight.w600,fontSize: 15),
        textStyleButtonPositive: TextStyle(color: AppColors.black_light,fontWeight: FontWeight.w600,fontSize: 15),
        textStyleDayButton: const TextStyle(fontSize: 20, color: AppColors.BLUE),
        textStyleYearButton: const TextStyle(fontSize: 18, color: AppColors.BLUE),
        textStyleDayHeader:  TextStyle(fontSize: 16, color: AppColors.BLUE),
        textStyleCurrentDayOnCalendar: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.PINK,
        ),
        textStyleDayOnCalendar: const TextStyle(fontSize: 18, color: Colors.black),
        textStyleDayOnCalendarSelected: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        decorationDateSelected: const BoxDecoration(
          color: AppColors.BLUE,
          shape: BoxShape.circle,
        ),
      ),
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
      ageController.text = formattedDate;
    }
  }
}
