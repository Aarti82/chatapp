import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/repository/screens/otp/otpscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'package:chatapp/repository/screens/widgets/uihelper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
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
                context: context, fontWeight: FontWeight.bold, fontFamily: '',
              ),
              UiHelper.customText(
                text: "your phone number",
                fontSize: 14,
                context: context, fontWeight: FontWeight.bold, fontFamily: '',
              ),

              const SizedBox(height: 40),

              UiHelper.customTextField(
                controller: phoneController,
                Text: "Phone Number",
                TextInputType: TextInputType.phone, context: context, onChanged: (String value) {  },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: UiHelper.customButton(
        buttonName: "Continue",
        callback: () {
          
         Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OTPScreen()),
          );

        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
