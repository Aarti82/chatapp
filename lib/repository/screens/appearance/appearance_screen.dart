import 'package:chatapp/domain/constants/cubits/themecubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chatapp/domain/constants/appcolors.dart';


class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          "Appearance",
          style: TextStyle(
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Theme Mode Section
                Text(
                  "Theme Mode",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.hintdarkmode
                        : AppColors.hintlightmode,
                  ),
                ),
                const SizedBox(height: 12),

                // Theme Options
                Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.containerdarkmode
                        : AppColors.containerlightmode,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _ThemeOption(
                        icon: Icons.light_mode_outlined,
                        title: "Light",
                        subtitle: "Always use light theme",
                        isSelected: state.themeType == ThemeType.light,
                        isDark: isDark,
                        onTap: () {
                          context.read<ThemeCubit>().setTheme(ThemeType.light);
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.hintdarkmode.withOpacity(0.2)
                            : AppColors.hintlightmode.withOpacity(0.2),
                      ),
                      _ThemeOption(
                        icon: Icons.dark_mode_outlined,
                        title: "Dark",
                        subtitle: "Always use dark theme",
                        isSelected: state.themeType == ThemeType.dark,
                        isDark: isDark,
                        onTap: () {
                          context.read<ThemeCubit>().setTheme(ThemeType.dark);
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.hintdarkmode.withOpacity(0.2)
                            : AppColors.hintlightmode.withOpacity(0.2),
                      ),
                      _ThemeOption(
                        icon: Icons.brightness_auto_outlined,
                        title: "System Default",
                        subtitle: "Match device theme",
                        isSelected: state.themeType == ThemeType.system,
                        isDark: isDark,
                        onTap: () {
                          context.read<ThemeCubit>().setTheme(ThemeType.system);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Preview Section
                Text(
                  "Preview",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.hintdarkmode
                        : AppColors.hintlightmode,
                  ),
                ),
                const SizedBox(height: 12),

                // Preview Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.containerdarkmode
                        : AppColors.containerlightmode,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.blue,
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "John Doe",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.textdarkmode
                                        : AppColors.textlightmode,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Hey! How are you?",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.hintdarkmode
                                        : AppColors.hintlightmode,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "12:30 PM",
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.hintdarkmode
                                  : AppColors.hintlightmode,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "This is a preview message",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Additional Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "System default follows your device's theme settings",
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.textdarkmode
                                : AppColors.textlightmode,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected
              ? Colors.blue
              : (isDark ? AppColors.textdarkmode : AppColors.textlightmode),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
        ),
      ),
      trailing: isSelected
          ? Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            )
          : null,
      onTap: onTap,
    );
  }
}
