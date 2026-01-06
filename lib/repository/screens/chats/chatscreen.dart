import 'dart:ui';
import 'package:chatapp/repository/screens/chat_detail/chat_detail_screen.dart';
import 'package:chatapp/repository/screens/chats/chat_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/services/user_service.dart';
// ✅ Add this import

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  final UserService _userService = UserService();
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
      backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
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
                  color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
                ),
              ),
              const Spacer(),
              Icon(
                CupertinoIcons.square_pencil,
                color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
              ),
              const SizedBox(width: 16),
              Icon(
                CupertinoIcons.line_horizontal_3,
                color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _storiesRow(bool isDark) {
    return SizedBox(
      height: 100,
      child: StreamBuilder<UserModel?>(
        stream: _userService.getCurrentUserStream(),
        builder: (context, snapshot) {
          final currentUser = snapshot.data;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            children: [
              _storyAdd(isDark, currentUser),
              _storyAvatar("Midala Hu..", image: true),
              _storyAvatar("Salsabila", initials: "SA", active: true),
            ],
          );
        },
      ),
    );
  }

  Widget _storyAdd(bool isDark, UserModel? user) {
    final hasPhoto = user?.photoURL.isNotEmpty ?? false;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.blue,
                backgroundImage: hasPhoto ? NetworkImage(user!.photoURL) : null,
                child: !hasPhoto
                    ? Text(
                        user?.initials ?? "YS",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_circle,
                    color: Colors.blue,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            user?.firstName ?? "Your Story",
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
                width: 2,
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

