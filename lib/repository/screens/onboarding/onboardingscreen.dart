import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/constants/cubits/themecubit.dart';
import 'package:chatapp/repository/screens/login/loginscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chatapp/repository/screens/widgets/uihelper.dart';

class Onboardingscreen extends StatelessWidget {
  const Onboardingscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.scaffolddark
              : AppColors.scaffoldlight,
          appBar: AppBar(
            backgroundColor: isDark
                ? AppColors.scaffolddark
                : AppColors.scaffoldlight,
            elevation: 0,
            actions: [
              // Theme Toggle Button
              IconButton(
                onPressed: () {
                  // Toggle between light and dark
                  final newTheme = isDark ? ThemeType.light : ThemeType.dark;
                  context.read<ThemeCubit>().setTheme(newTheme);
                },
                icon: Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode,
                  color: isDark
                      ? AppColors.textdarkmode
                      : AppColors.textlightmode,
                ),
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UiHelper.customImage(imgUrl: "onboarding.png"),
                const SizedBox(height: 20),
                UiHelper.customText(
                  text: "Connect easily with",
                  fontSize: 24,
                  fontFamily: "bold",
                  fontWeight: FontWeight.bold,
                  context: context,
                ),
                UiHelper.customText(
                  text: "your family and friends",
                  fontSize: 24,
                  fontFamily: "bold",
                  fontWeight: FontWeight.bold,
                  context: context,
                ),
                UiHelper.customText(
                  text: "over countries",
                  fontSize: 24,
                  fontFamily: "bold",
                  fontWeight: FontWeight.bold,
                  context: context,
                ),
              ],
            ),
          ),
          floatingActionButton: UiHelper.customButton(
            buttonName: "Start Messaging",
            callback: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}
