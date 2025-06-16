


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/common_button.dart';
import 'package:smart_ring/app/app_widget/common_text_field_widget.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/modules/login_screen_module/login_screen_controller.dart';
import 'package:smart_ring/app/routes/app_pages.dart';
import '../../theme/app_colors.dart';

class LoginScreenPage extends StatelessWidget {
  LoginScreenPage({super.key});
  final LoginScreenController controller = Get.put(LoginScreenController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.WHITE_IVORY,
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                _loginHeader(),
                _loginTitle(),
                2.kh,
                _loginToggle(),
                2.kh,
                Obx(() => controller.isEmailLogin.value
                    ? _emailFields()
                    : _mobileFields()),
                2.5.kh,
                _loginButton(context),
                2.5.kh,
                _signupLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginHeader() {
    return Image.asset(
      "assets/images/ringImage.png",
      height: 200,
      width: 200,
    );
  }

  Widget _loginTitle() {
    return Column(
      children: const [
        Text("Sign In", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text("Log in to access your account", style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _loginToggle() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          checkmarkColor: AppColors.WHITE_IVORY,
          label: Text("Email", style: TextStyle(color: AppColors.WHITE_IVORY)),
          selected: controller.isEmailLogin.value,
          backgroundColor: CupertinoColors.activeBlue,
          selectedColor: CupertinoColors.activeBlue,
          onSelected: (_) => controller.isEmailLogin.value = true,
        ),
        const SizedBox(width: 12),
        ChoiceChip(
          checkmarkColor: AppColors.WHITE_IVORY,
          label: const Text("Mobile", style: TextStyle(color: AppColors.WHITE_IVORY)),
          selected: !controller.isEmailLogin.value,
          backgroundColor: CupertinoColors.activeBlue,
          selectedColor: CupertinoColors.activeBlue,
          onSelected: (_) => controller.isEmailLogin.value = false,
        ),
      ],
    ));
  }

  Widget _emailFields() {
    return Column(
      children: [
        CommonTextFieldWidget(
          keyboardType: TextInputType.emailAddress,
          hint: "example@gmail.com",
          obscureText: false,
          controller: controller.emailController,
          onChanged: (value) => controller.emailController.text = value,
          validator: (value) {
            if (value == null || value.isEmpty) return "Email is required";
            if (!value.contains('@')) return "Enter a valid email";
            return null;
          },
        ),
        1.5.kh,
        Obx(() => CommonTextFieldWidget(
          keyboardType: TextInputType.visiblePassword,
          hint: "example@123",
          obscureText: controller.showPassword.value,
          controller: controller.passwordController,
          onChanged: (value) => controller.passwordController.text = value,
          validator: (value) {
            if (value == null || value.isEmpty) return "Password is required";
            if (!value.contains('@')) return "Enter a valid password";
            return null;
          },
          suffixIcon: IconButton(
            icon: Icon(
              controller.showPassword.value ? Icons.visibility_off : Icons.visibility,
              color: AppColors.GREY,
            ),
            onPressed: controller.changeShowPasswordStatus,
          ),
        )),
      ],
    );
  }

  Widget _mobileFields() {
    return Column(
      children: [
        CommonTextFieldWidget(
          hint: "e.g-7898767889",
          keyboardType: TextInputType.phone,
          obscureText: false,
          controller: controller.mobileController,
          onChanged: (value) => controller.mobileController.text = value,
          validator: (value) {
            if (value == null || value.isEmpty) return "Mobile number is required";
            if (value.length != 10) return "Enter a valid 10-digit mobile number";
            return null;
          },
        ),
        1.5.kh,
        CommonTextFieldWidget(
          hint: "e.g-7865",
          keyboardType: TextInputType.phone,
          obscureText: false,
          controller: controller.otpController,
          onChanged: (value) => controller.otpController.text = value,
          validator: (value) {
            if (value == null || value.isEmpty) return "OTP is required";
            if (value.length != 4) return "Enter a 4-digit OTP";
            return null;
          },
        ),
      ],
    );
  }

  Widget _loginButton(BuildContext context) {
    return Obx(() =>
            CommonButton(onPressed: (){
               controller.verifyAndLogin();
                  FocusScope.of(context).unfocus();
            },isLoading: controller.showLoader.value,btnText: "Sign in"),
    );
  }

  Widget _signupLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Don’t have an account? "),
        TextButton(
          onPressed: () => Get.toNamed(Routes.SIGN_UP_SCREEN),
          child: Text("Sign up", style: TextStyle(color: AppColors.BLUE)),
        ),
      ],
    );
  }
}
