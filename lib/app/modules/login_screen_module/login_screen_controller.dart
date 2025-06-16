import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/custom_snack_bar.dart';
import 'package:smart_ring/app/routes/app_pages.dart';
import 'package:smart_ring/app/utils/connectionChecker.dart';
import 'package:smart_ring/app/utils/user_preferences.dart';

class LoginScreenController extends GetxController {
  var showPassword = false.obs;
  var isEmailValid = false.obs;
  var emailError = RxString('');
  var passwordError = RxString('');
  var showLoader = false.obs;
  final RegExp _emailRegExp = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
  final RxBool isEmailLogin = true.obs;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isValidEmail(String email) {
    return _emailRegExp.hasMatch(email);
  }

  void changeShowPasswordStatus() {
    showPassword.value = !showPassword.value;
  }

  FirebaseAuth auth = FirebaseAuth.instance;


  Future<void> verifyAndLogin() async {
    bool hasConnection = await MyFunctions.isConnected();

    if (emailController.text.isEmpty) {
      showSnackbar("Email Required", "Field can't be empty");
      return;
    }

    if (!isValidEmail(emailController.text)) {
      showSnackbar("Invalid Email", "Enter valid email");
      return;
    }

    if (passwordController.text.isEmpty) {
      showSnackbar("Password Required", "Field can't be empty");
      return;
    }

    if (passwordController.text.length < 8) {
       showSnackbar("Invalid Password", "Minimum password length is 8 characters");
      return;
    }

    if (!hasConnection) {
      showSnackbar("No Internet", "Check your connection and try again");
      return;
    }

    await login(emailController.text.trim(), passwordController.text.trim());
  }

  Future<void> login(String email, String password) async {
    try {
      showLoader.value = true;
      final userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final idToken = await userCredential.user!.getIdToken();
        await UserPref().saveUserId(auth.currentUser!.uid);
        await UserPref().setUserEmail(email);
        await UserPref().setUserPass(password);
        await UserPref.setToken(idToken!);
        showLoader.value = false;
        Get.offAllNamed(Routes.DASH_BOARD_SCREEN);
      }
      else {
        showLoader.value = false;
        await UserPref().setUserEmail("");
        await UserPref().setUserPass("");
        await UserPref.setToken("");
        showSnackbar("Login Failed", "Something went wrong, please try again.");
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email format.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid credentials. Please check your email or password.';
          break;
        default:
          errorMessage = e.message ?? 'Login failed. Please try again.';
      }
      showSnackbar("Login Failed", errorMessage);
      print("Login error: ${e.message}");
    }finally {
      showLoader.value = false;
    }
  }
}
