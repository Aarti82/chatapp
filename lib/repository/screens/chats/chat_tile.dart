import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

class ChatTile extends StatelessWidget {
  final String name;
  final String message;
  final String time;
  final int unread;
  final bool online;
  final String? image;
  final String? initials;

  const ChatTile({
    super.key,
    required this.name,
    required this.message,
    required this.time,
    this.unread = 0,
    this.online = false,
    this.image,
    this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.buttonlightmode,
            backgroundImage: image != null ? NetworkImage(image!) : null,
            child: image == null
                ? Text(
                    initials ?? name[0],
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
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        message,
        style: TextStyle(
          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
            ),
          ),
          if (unread > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
                shape: BoxShape.circle,
              ),
              child: Text(
                unread.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
