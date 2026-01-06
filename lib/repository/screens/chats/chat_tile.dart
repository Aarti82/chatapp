import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/repository/screens/chat_detail/chat_detail_screen.dart';
import 'package:flutter/material.dart';

class ChatTile extends StatelessWidget {
  final String name;
  final String message;
  final String? initials;
  final bool online;
  final int unread;

  const ChatTile({
    super.key,
    required this.name,
    required this.message,
    this.initials,
    this.online = false,
    this.unread = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue,
            child: initials != null
                ? Text(
                    initials!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          if (online)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? AppColors.scaffolddark
                        : AppColors.scaffoldlight,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
        ),
      ),
      subtitle: Text(
        message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
        ),
      ),
      trailing: unread > 0
          ? CircleAvatar(
              radius: 10,
              backgroundColor: Colors.blue,
              child: Text(
                unread.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            )
          : null,
      onTap: () {
        // ✅ Navigate to chat detail screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              receiver: UserModel(
                uid: 'temp_id',
                firstName: name.split(' ').first,
                lastName: name.split(' ').length > 1
                    ? name.split(' ').last
                    : '',
                displayName: name,
                phoneNumber: '+1234567890',
                photoURL: '',
              ),
            ),
          ),
        );
      },
    );
  }
}
