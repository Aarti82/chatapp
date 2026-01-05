import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

import 'bloc/otp_bloc.dart';
// import "package:chatapp/repository/screens/home/home_screen.dart";
import 'package:chatapp/repository/screens/profile/profilescreen.dart';


import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/repository/screens/widgets/uihelper.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _otpController = TextEditingController();
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  Timer? _timer;
  int _secondsLeft = 30;

  @override
  void initState() {
    super.initState();
    _startTimer();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(_shakeController);
  }

  void _startTimer() {
    _secondsLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
        context.read<OtpBloc>().add(ResendOtp());
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

   final pinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: isDark
            ? AppColors.otptextdark
            : AppColors.otptextlight, // ✅ BLACK IN LIGHT MODE
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.otpdarkmode : AppColors.otplightmode,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
        ),
      ),
    );

    return BlocProvider(
      create: (_) => OtpBloc(),
      child: BlocListener<OtpBloc, OtpState>(
        listener: (context, state) {
          if (state is OtpError) {
            _shakeController.forward(from: 0);
            _otpController.clear();
          }
          if (state is OtpSuccess) {
            Navigator.pushReplacementNamed(context, "/home");
          }
          if (state is OtpResendReady) {
            _startTimer();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: isDark
                ? AppColors.scaffolddark
                : AppColors.scaffoldlight,
            leading: IconButton(
              icon: const Icon(CupertinoIcons.back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  UiHelper.customText(
                    text: "Enter Code",
                    fontSize: 24,
                    context: context,
                    fontWeight: FontWeight.bold,
                    fontFamily: "bold",
                  ),
                  const SizedBox(height: 10),

                  AnimatedBuilder(
                    animation: _shakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_shakeAnimation.value, 0),
                        child: child,
                      );
                    },
                    child: Pinput(
                      controller: _otpController,
                      length: 6,
                      defaultPinTheme: pinTheme,
                      autofocus: true,
                     onSubmitted: (value) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Profilescreen(),
                          ),
                        );
                      },
                    //  AndroidSmsAutofillMethod:
                    //       AndroidSmsAutofillMethod.smsUserConsentApi,
                    //   listenForMultipleSmsOnAndroid: false,

                      onCompleted: (pin) {
                        context.read<OtpBloc>().add(SubmitOtp(pin));
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  _secondsLeft > 0
                      ? Text("Resend OTP in $_secondsLeft s")
                      : TextButton(
                          onPressed: () {
                            context.read<OtpBloc>().add(ResendOtp());
                          },
                          child: const Text("Resend OTP"),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
