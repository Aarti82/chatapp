import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  String query = "";

  final List<Map<String, dynamic>> chats = [
    {
      "name": "Athalia Putri",
      "message": "Good morning, did you sleep well?",
      "online": true,
      "unread": 1,
    },
    {
      "name": "Raki Devon",
      "message": "How is it going?",
      "initials": "RD",
      "online": false,
      "unread": 0,
    },
    {
      "name": "Erlan Sadewa",
      "message": "Aight, noted",
      "online": false,
      "unread": 1,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredChats = chats.where((chat) {
      final name = chat["name"].toLowerCase();
      final msg = chat["message"].toLowerCase();
      return name.contains(query) || msg.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.scaffolddark
          : AppColors.scaffoldlight,
      body: SafeArea(
        child: Column(
          children: [
            _blurAppBar(isDark),
            _storiesRow(isDark),
            _searchBar(isDark),
            Expanded(child: _chatList(isDark, filteredChats)),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────── AppBar
  Widget _blurAppBar(bool isDark) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: (isDark ? AppColors.scaffolddark : AppColors.scaffoldlight)
              .withOpacity(0.85),
          child: Row(
            children: [
              Text(
                "Chats",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textdarkmode
                      : AppColors.textlightmode,
                ),
              ),
              const Spacer(),
              Icon(
                CupertinoIcons.square_pencil,
                color: isDark
                    ? AppColors.textdarkmode
                    : AppColors.textlightmode,
              ),
              const SizedBox(width: 16),
              Icon(
                CupertinoIcons.line_horizontal_3,
                color: isDark
                    ? AppColors.textdarkmode
                    : AppColors.textlightmode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────── Stories
  Widget _storiesRow(bool isDark) {
    return SizedBox(
      height: 100,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        children: [
          _storyAdd(isDark),
          _storyAvatar("Midala Hu..", image: true),
          _storyAvatar("Salsabila", initials: "SA", active: true),
        ],
      ),
    );
  }

  Widget _storyAdd(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: isDark
                ? AppColors.containerdarkmode
                : AppColors.containerlightmode,
            child: Icon(
              Icons.add,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Your Story",
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _storyAvatar(
    String name, {
    String? initials,
    bool image = false,
    bool active = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: active ? Colors.blue : Colors.transparent,
              ),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Colors.blue,
              backgroundImage: image
                  ? const NetworkImage("https://i.pravatar.cc/150")
                  : null,
              child: image
                  ? null
                  : Text(
                      initials ?? "",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Text(name, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // ──────────────────────────────── Search (NOW WORKING)
  Widget _searchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => query = value.toLowerCase().trim());
        },
        decoration: InputDecoration(
          hintText: "Search",
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
          filled: true,
          fillColor: isDark
              ? AppColors.containerdarkmode
              : AppColors.containerlightmode,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────── Chat List (FILTERED)
  Widget _chatList(bool isDark, List<Map<String, dynamic>> list) {
    return ListView(
      children: list.map((chat) {
        return ChatTile(
          name: chat["name"],
          message: chat["message"],
          initials: chat["initials"],
          online: chat["online"] ?? false,
          unread: chat["unread"] ?? 0,
        );
      }).toList(),
    );
  }
}

// ──────────────────────────────── Chat Tile (UNCHANGED)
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
      onTap: () {},
    );
  }
}
