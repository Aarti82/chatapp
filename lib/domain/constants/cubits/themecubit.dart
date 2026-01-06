import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeType { light, dark, system }

class ThemeState {
  final ThemeType themeType;
  final ThemeMode themeMode;

  ThemeState({required this.themeType, required this.themeMode});

  ThemeState copyWith({ThemeType? themeType, ThemeMode? themeMode}) {
    return ThemeState(
      themeType: themeType ?? this.themeType,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeKey = 'app_theme';

  ThemeCubit()
    : super(
        ThemeState(themeType: ThemeType.system, themeMode: ThemeMode.system),
      ) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeString = prefs.getString(_themeKey) ?? 'system';
      final themeType = ThemeType.values.firstWhere(
        (e) => e.toString() == 'ThemeType.$themeString',
        orElse: () => ThemeType.system,
      );
      _updateTheme(themeType);
    } catch (e) {
      print("Error loading theme: $e");
    }
  }

  Future<void> setTheme(ThemeType themeType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, themeType.toString().split('.').last);
      _updateTheme(themeType);
    } catch (e) {
      print("Error saving theme: $e");
    }
  }

  void _updateTheme(ThemeType themeType) {
    ThemeMode themeMode;
    switch (themeType) {
      case ThemeType.light:
        themeMode = ThemeMode.light;
        break;
      case ThemeType.dark:
        themeMode = ThemeMode.dark;
        break;
      case ThemeType.system:
        themeMode = ThemeMode.system;
        break;
    }

    emit(ThemeState(themeType: themeType, themeMode: themeMode));
  }
}
