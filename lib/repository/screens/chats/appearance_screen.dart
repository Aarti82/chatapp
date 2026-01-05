import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chatapp/domain/constants/cubits/themecubit.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Appearance")),
      body: SwitchListTile(
        title: const Text("Dark Mode"),
        value: isDark,
        onChanged: (_) {
          context.read<Themecubit>().toggletheme();
        },
      ),
    );
  }
}
