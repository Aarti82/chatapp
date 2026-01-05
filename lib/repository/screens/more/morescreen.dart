import 'package:flutter/material.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("More")),
      body: SafeArea(
        child: ListView(
          children: [
            // 👤 Profile Header
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: const Text(
                "Sujal Dave",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text("+62 1309 - 1710 - 1920"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),

            const Divider(),

            _MoreItem(icon: Icons.person_outline, title: "Account"),
            _MoreItem(icon: Icons.chat_bubble_outline, title: "Chats"),
            _MoreItem(icon: Icons.brightness_6_outlined, title: "Appearance"),
            _MoreItem(icon: Icons.notifications_none, title: "Notification"),
            _MoreItem(icon: Icons.lock_outline, title: "Privacy"),
            _MoreItem(icon: Icons.bar_chart_outlined, title: "Data Usage"),
            _MoreItem(icon: Icons.help_outline, title: "Help"),
            _MoreItem(
              icon: Icons.group_add_outlined,
              title: "Invite Your Friends",
            ),
          ],
        ),
      ),
    );
  }
}

// =======================
// More Item
// =======================
class _MoreItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _MoreItem({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {},
    );
  }
}
