import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/services/user_service.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final UserService _userService = UserService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _searchQuery = '';
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
        _filterUsers();
      });
    });
  }

  Future<void> _loadUsers() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      final snapshot = await _firestore.collection('users').get();

      setState(() {
        _allUsers = snapshot.docs
            .where((doc) => doc.id != currentUserId)
            .map((doc) => UserModel.fromMap(doc.data(), doc.id))
            .toList();
        _filteredUsers = List.from(_allUsers);
      });
    } catch (e) {
      print("Error loading users: $e");
    }
  }

  void _filterUsers() {
    if (_searchQuery.isEmpty) {
      setState(() {
        _filteredUsers = List.from(_allUsers);
      });
    } else {
      setState(() {
        _filteredUsers = _allUsers.where((user) {
          return user.displayName.toLowerCase().contains(_searchQuery) ||
              user.firstName.toLowerCase().contains(_searchQuery) ||
              user.lastName.toLowerCase().contains(_searchQuery) ||
              user.phoneNumber.contains(_searchQuery);
        }).toList();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
          "Contacts",
          style: TextStyle(
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.person_add,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
            onPressed: () {
              // TODO: Add new contact functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Add contact feature coming soon"),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.more_vert,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(isDark),

          // My Profile Card
          StreamBuilder<UserModel?>(
            stream: _userService.getCurrentUserStream(),
            builder: (context, snapshot) {
              final currentUser = snapshot.data;
              if (currentUser == null) return const SizedBox.shrink();

              return _buildMyProfileCard(isDark, currentUser);
            },
          ),

          // Contacts Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  "${_filteredUsers.length} ${_filteredUsers.length == 1 ? 'Contact' : 'Contacts'}",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.hintdarkmode
                        : AppColors.hintlightmode,
                  ),
                ),
              ],
            ),
          ),

          // Contacts List
          Expanded(
            child: _filteredUsers.isEmpty
                ? _buildEmptyState(isDark)
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: ListView.builder(
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        return ContactTile(
                          user: _filteredUsers[index],
                          isDark: isDark,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadUsers,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  // My Profile Card (like WhatsApp)
  Widget _buildMyProfileCard(bool isDark, UserModel user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.containerdarkmode
            : AppColors.containerlightmode,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blue,
            backgroundImage: user.photoURL.isNotEmpty
                ? NetworkImage(user.photoURL)
                : null,
            child: user.photoURL.isEmpty
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.displayName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textdarkmode
                            : AppColors.textlightmode,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "You",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  "Message yourself",
                  style: TextStyle(
                    fontSize: 12,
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
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
        ),
        decoration: InputDecoration(
          hintText: "Search contacts...",
          hintStyle: TextStyle(
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: isDark
                        ? AppColors.hintdarkmode
                        : AppColors.hintlightmode,
                  ),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          filled: true,
          fillColor: isDark
              ? AppColors.containerdarkmode
              : AppColors.containerlightmode,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _searchQuery.isNotEmpty ? Icons.search_off : Icons.people_outline,
            size: 80,
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty ? "No contacts found" : "No contacts yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? "Try a different search"
                : "Users who sign up will appear here",
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.group_add),
                title: const Text("Invite friends"),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement invite
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text("Refresh contacts"),
                onTap: () {
                  Navigator.pop(context);
                  _loadUsers();
                },
              ),
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text("Sort contacts"),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement sorting
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// Contact Tile Component
// ==========================================
class ContactTile extends StatelessWidget {
  final UserModel user;
  final bool isDark;

  const ContactTile({super.key, required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue,
            backgroundImage: user.photoURL.isNotEmpty
                ? NetworkImage(user.photoURL)
                : null,
            child: user.photoURL.isEmpty
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                : null,
          ),
          // Online indicator (you can add real-time presence later)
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
        user.displayName,
        style: TextStyle(
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        user.phoneNumber,
        style: TextStyle(
          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          fontSize: 13,
        ),
      ),
      trailing: IconButton(
        icon: Icon(Icons.chat_bubble_outline, color: Colors.blue),
        onPressed: () {
          // TODO: Navigate to chat with this user
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Chat with ${user.displayName}")),
          );
        },
      ),
      onTap: () {
        _showContactDetails(context, user);
      },
    );
  }

  void _showContactDetails(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue,
                  backgroundImage: user.photoURL.isNotEmpty
                      ? NetworkImage(user.photoURL)
                      : null,
                  child: user.photoURL.isEmpty
                      ? Text(
                          user.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  user.displayName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.phoneNumber,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _actionButton(
                      icon: Icons.message,
                      label: "Message",
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Navigate to chat
                      },
                    ),
                    _actionButton(
                      icon: Icons.call,
                      label: "Call",
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Initiate call
                      },
                    ),
                    _actionButton(
                      icon: Icons.videocam,
                      label: "Video",
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Initiate video call
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
