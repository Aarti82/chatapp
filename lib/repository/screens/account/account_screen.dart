import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/services/user_service.dart';
import 'package:chatapp/repository/screens/onboarding/onboardingscreen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog

              await UserService().logout();

              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Onboardingscreen()),
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userService = UserService();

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
          "Account",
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
        child: StreamBuilder<UserModel?>(
          stream: userService.getCurrentUserStream(),
          builder: (context, snapshot) {
            final user = snapshot.data;
            final isLoading =
                snapshot.connectionState == ConnectionState.waiting;
            final hasPhoto = user?.photoURL.isNotEmpty ?? false;

            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Picture
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.blue,
                          backgroundImage: hasPhoto
                              ? NetworkImage(user!.photoURL)
                              : null,
                          child: !hasPhoto
                              ? Text(
                                  user?.initials ?? "U",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.scaffolddark
                                    : Colors.white,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // User Information Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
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
                        // Name Section
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              color: isDark
                                  ? AppColors.textdarkmode
                                  : AppColors.textlightmode,
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Name",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.hintdarkmode
                                          : AppColors.hintlightmode,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user?.displayName ?? "Unknown",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.textdarkmode
                                          : AppColors.textlightmode,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        Divider(
                          color: isDark
                              ? AppColors.hintdarkmode.withOpacity(0.2)
                              : AppColors.hintlightmode.withOpacity(0.2),
                        ),
                        const SizedBox(height: 20),

                        // Phone Section
                        Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              color: isDark
                                  ? AppColors.textdarkmode
                                  : AppColors.textlightmode,
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Phone",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.hintdarkmode
                                          : AppColors.hintlightmode,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user?.phoneNumber ?? "Not set",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.textdarkmode
                                          : AppColors.textlightmode,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        Divider(
                          color: isDark
                              ? AppColors.hintdarkmode.withOpacity(0.2)
                              : AppColors.hintlightmode.withOpacity(0.2),
                        ),
                        const SizedBox(height: 20),

                        // Email Section (Optional)
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              color: isDark
                                  ? AppColors.textdarkmode
                                  : AppColors.textlightmode,
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Email",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.hintdarkmode
                                          : AppColors.hintlightmode,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Not set",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.textdarkmode
                                          : AppColors.textlightmode,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.add_circle_outline,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Account Settings
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.containerdarkmode
                          : AppColors.containerlightmode,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _AccountOption(
                          icon: Icons.lock_outline,
                          title: "Change Password",
                          isDark: isDark,
                          onTap: () {
                            // TODO: Implement change password
                          },
                        ),
                        Divider(
                          height: 1,
                          color: isDark
                              ? AppColors.hintdarkmode.withOpacity(0.2)
                              : AppColors.hintlightmode.withOpacity(0.2),
                        ),
                        _AccountOption(
                          icon: Icons.security_outlined,
                          title: "Privacy & Security",
                          isDark: isDark,
                          onTap: () {
                            // TODO: Implement privacy settings
                          },
                        ),
                        Divider(
                          height: 1,
                          color: isDark
                              ? AppColors.hintdarkmode.withOpacity(0.2)
                              : AppColors.hintlightmode.withOpacity(0.2),
                        ),
                        _AccountOption(
                          icon: Icons.notifications_outlined,
                          title: "Notifications",
                          isDark: isDark,
                          onTap: () {
                            // TODO: Implement notification settings
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Logout Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => _logout(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              "Logout",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AccountOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isDark;
  final VoidCallback onTap;

  const _AccountOption({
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
