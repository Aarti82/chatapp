import 'package:chatapp/domain/constants/cubits/themecubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp/repository/screens/onboarding/onboardingscreen.dart';
import 'package:chatapp/repository/screens/bottomnav/bottomnavbar.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Chat App',
            debugShowCheckedModeBanner: false,
            themeMode: state.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: AppColors.scaffoldlight,
              primaryColor: Colors.blue,
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.scaffoldlight,
                elevation: 0,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.scaffolddark,
              primaryColor: Colors.blue,
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.scaffolddark,
                elevation: 0,
              ),
              useMaterial3: true,
            ),
            home: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Scaffold(
                    backgroundColor: state.themeMode == ThemeMode.dark
                        ? AppColors.scaffolddark
                        : AppColors.scaffoldlight,
                    body: const Center(child: CircularProgressIndicator()),
                  );
                }

        
                if (snapshot.hasData) {
                  return const BottomNavScreen();
                }

            
                return const Onboardingscreen();
              },
            ),
          );
        },
      ),
    );
  }
}
