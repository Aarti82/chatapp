import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/services/user_service.dart';
import 'package:chatapp/repository/screens/account/account_screen.dart';
import 'package:chatapp/repository/screens/appearance/appearance_screen.dart'; // ✅ Add this

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userService = UserService();

    return Scaffold(
      backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
        elevation: 0,
        title: Text(
          "More",
          style: TextStyle(
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<UserModel?>(
          stream: userService.getCurrentUserStream(),
          builder: (context, snapshot) {
            final user = snapshot.data;
            final isLoading = snapshot.connectionState == ConnectionState.waiting;
            final hasPhoto = user?.photoURL.isNotEmpty ?? false;

            return ListView(
              children: [
                // Profile Header - Tap to open Account
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AccountScreen()),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.containerdarkmode
                          : AppColors.containerlightmode,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.blue,
                          backgroundImage: hasPhoto ? NetworkImage(user!.photoURL) : null,
                          child: !hasPhoto
                              ? isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      user?.initials ?? "U",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.displayName ?? "Loading...",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textdarkmode
                                      : AppColors.textlightmode,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.phoneNumber ?? "",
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
                        Icon(
                          Icons.chevron_right,
                          color: isDark
                              ? AppColors.textdarkmode
                              : AppColors.textlightmode,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Menu Items
                _MoreItem(
                  icon: Icons.person_outline,
                  title: "Account",
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AccountScreen()),
                    );
                  },
                ),
                _MoreItem(
                  icon: Icons.chat_bubble_outline,
                  title: "Chats",
                  isDark: isDark,
                  onTap: () {},
                ),
                _MoreItem(
                  icon: Icons.brightness_6_outlined,
                  title: "Appearance",
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AppearanceScreen()),
                    );
                  },
                ),
                _MoreItem(
                  icon: Icons.notifications_none,
                  title: "Notification",
                  isDark: isDark,
                  onTap: () {},
                ),
                _MoreItem(
                  icon: Icons.lock_outline,
                  title: "Privacy",
                  isDark: isDark,
                  onTap: () {},
                ),
                _MoreItem(
                  icon: Icons.bar_chart_outlined,
                  title: "Data Usage",
                  isDark: isDark,
                  onTap: () {},
                ),
                _MoreItem(
                  icon: Icons.help_outline,
                  title: "Help",
                  isDark: isDark,
                  onTap: () {},
                ),
                _MoreItem(
                  icon: Icons.group_add_outlined,
                  title: "Invite Your Friends",
                  isDark: isDark,
                  onTap: () {},
                ),

                const SizedBox(height: 40),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MoreItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isDark;
  final VoidCallback onTap;

  const _MoreItem({
    required this.icon,
    required this.title,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
      ),
      onTap: onTap,
    );
  }
}
