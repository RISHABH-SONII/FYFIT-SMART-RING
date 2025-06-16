

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/common_button.dart';
import 'package:smart_ring/app/app_widget/common_text_field_widget.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';
import 'package:smart_ring/app/modules/signup_screen_module/signup_screen_controller.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

class SignUpScreenPage extends StatelessWidget {
  SignUpScreenPage({super.key});

  final SignUpScreenController controller = Get.put(SignUpScreenController());
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _signUpHeader(),
                  _signUpTitle(),
                  2.kh,
                  _nameField(),
                  2.kh,
                  _dobField(),
                  2.kh,
                  _mobileField(),
                  2.kh,
                  _emailField(),
                  2.kh,
                  _passwordField(),
                  2.kh,
                  _signUpButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _signUpHeader() {
    return Image.asset(
      "assets/images/ringImage.png",
      height: 200,
      width: 200,
    );
  }

  Widget _signUpTitle() {
    return Column(
      children: const [
        Text("Sign Up", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text("Log in to access your account", style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _nameField() {
    return CommonTextFieldWidget(
      onChanged: (value) => controller.userNameController.text = value,
      obscureText: false,
      hint: "Enter Your Name",
      controller: controller.userNameController,
      validator: (value) => value == null || value.trim().isEmpty
          ? "User Name is required"
          : null,
    );
  }

  Widget _dobField() {
    return GestureDetector(
      onTap: () => controller.selectCustomDate(Get.context!),
      child: CommonTextFieldWidget(
        onChanged: (value) => controller.ageController.text = value,
        keyboardType: TextInputType.datetime,
        isEnable: false,
        obscureText: false,
        hint: "Enter Date of Birth",
        controller: controller.ageController,
        validator: (value) => value == null || value.trim().isEmpty
            ? "Date of Birth is required"
            : null,
      ),
    );
  }

  Widget _mobileField() {
    return CommonTextFieldWidget(
      onChanged: (value) => controller.mobileNoController.text = value,
      keyboardType: const TextInputType.numberWithOptions(),
      obscureText: false,
      hint: "Enter Mobile No.",
      controller: controller.mobileNoController,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Mobile No. is required";
        } else if (value.length != 10) {
          return "Enter a valid 10-digit mobile number";
        }
        return null;
      },
    );
  }

  Widget _emailField() {
    return CommonTextFieldWidget(
      onChanged: (value) => controller.userEmailController.text = value,
      obscureText: false,
      hint: "Enter Your Email",
      controller: controller.userEmailController,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Email is required";
        } else if (!value.contains('@') || !value.contains('.')) {
          return "Enter a valid email";
        }
        return null;
      },
    );
  }

  Widget _passwordField() {
    return Obx(
          () => CommonTextFieldWidget(
        onChanged: (value) => controller.passwordController.text = value,
        suffixIcon: IconButton(
          icon: Icon(
            controller.showPassword.value ? Icons.visibility_off : Icons.visibility,
            color: AppColors.GREY,
          ),
          onPressed: controller.changeShowPasswordStatus,
        ),
        obscureText: controller.showPassword.value,
        hint: "Set Password",
        controller: controller.passwordController,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Password is required";
          } else if (value.length < 6) {
            return "Password must be at least 6 characters";
          }
          return null;
        },
      ),
    );
  }

  Widget _signUpButtons() {
    return Row(
      children: [
        Expanded(
          child: CommonButton(
            onPressed: () => Get.back(),
            btnText: "Back to login",
            btnColor: CupertinoColors.activeBlue,
          ),
        ),
        10.kw,
        Expanded(
          child: Obx(
                () => CommonButton(
              onPressed: () async {
                if (!controller.showLoader.value &&
                    (_formKey.currentState?.validate() ?? false)) {
                  FocusScope.of(Get.context!).unfocus();
                  await controller.verifyAndSignUp();
                }
              },
              isLoading: controller.showLoader.value,
              btnText: "Sign Up",
              btnColor: CupertinoColors.activeBlue,
            ),
          ),
        ),
      ],
    );
  }
}
