import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/repository/screens/otp/otpscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:chatapp/repository/screens/widgets/uihelper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  String? errorText;
  bool isLoading = false;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void validateAndProceed() {
    setState(() {
      errorText = null;
    });

    String phone = phoneController.text.trim();

    // Validation
    if (phone.isEmpty) {
      setState(() {
        errorText = "Phone number is required";
      });
      return;
    }

    if (phone.length != 10) {
      setState(() {
        errorText = "Phone number must be exactly 10 digits";
      });
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      setState(() {
        errorText = "Please enter only numbers";
      });
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OTPScreen(phoneNumber: "+91$phone")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.scaffolddark
            : AppColors.scaffoldlight,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.scaffolddark
          : AppColors.scaffoldlight,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              UiHelper.customText(
                text: "Enter Your Phone Number",
                fontSize: 24,
                context: context,
                fontWeight: FontWeight.bold,
                fontFamily: "bold",
              ),
              const SizedBox(height: 10),
              UiHelper.customText(
                text: "Please confirm your country code and enter",
                fontSize: 14,
                context: context,
                fontWeight: FontWeight.bold,
                fontFamily: '',
              ),
              UiHelper.customText(
                text: "your phone number",
                fontSize: 14,
                context: context,
                fontWeight: FontWeight.bold,
                fontFamily: '',
              ),
              const SizedBox(height: 40),
              UiHelper.customTextField(
                controller: phoneController,
                text: "Phone Number", // ✅ CHANGED: Text → text
                textInputType: TextInputType
                    .phone, // ✅ CHANGED: TextInputType → textInputType
                context: context,
                maxLength: 10,
                errorText: errorText,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (String value) {
                  if (errorText != null) {
                    setState(() {
                      errorText = null;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: UiHelper.customButton(
        buttonName: isLoading ? "Please wait..." : "Continue",
        callback: isLoading ? () {} : validateAndProceed,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
