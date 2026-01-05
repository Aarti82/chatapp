import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Same contacts you had (just moved into a list so we can filter)
  final List<ContactTile> _allContacts = const [
    ContactTile(
      name: "Athalia Putri",
      subtitle: "Last seen yesterday",
      image: "https://i.pravatar.cc/150?img=1",
    ),
    ContactTile(
      name: "Erlan Sadewa",
      subtitle: "Online",
      image: "https://i.pravatar.cc/150?img=2",
      online: true,
    ),
    ContactTile(
      name: "Midala Huera",
      subtitle: "Last seen 3 hours ago",
      image: "https://i.pravatar.cc/150?img=3",
    ),
    ContactTile(
      name: "Nafisa Gitari",
      subtitle: "Online",
      image: "https://i.pravatar.cc/150?img=4",
      online: true,
    ),
    ContactTile(
      name: "Raki Devon",
      subtitle: "Online",
      initials: "RD",
      online: true,
    ),
    ContactTile(
      name: "Salsabila Akira",
      subtitle: "Last seen 30 minutes ago",
      initials: "SA",
    ),
  ];

  late List<ContactTile> _filteredContacts;

  @override
  void initState() {
    super.initState();
    _filteredContacts = List.from(_allContacts);

    _searchController.addListener(() {
      final q = _searchController.text.trim().toLowerCase();
      setState(() {
        if (q.isEmpty) {
          _filteredContacts = List.from(_allContacts);
        } else {
          _filteredContacts = _allContacts.where((c) {
            return c.name.toLowerCase().contains(q) ||
                (c.initials?.toLowerCase().contains(q) ?? false);
          }).toList();
        }
      });
    });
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
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _searchBar(isDark),
          Expanded(
            child: ListView(
              children: _filteredContacts, // ✅ now filtered dynamically
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController, // ✅ added
        style: TextStyle(
          color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
        ),
        decoration: InputDecoration(
          hintText: "Search",
          hintStyle: TextStyle(
            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
          ),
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
}

class ContactTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? image;
  final String? initials;
  final bool online;

  const ContactTile({
    super.key,
    required this.name,
    required this.subtitle,
    this.image,
    this.initials,
    this.online = false,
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
                    initials ?? "",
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
        subtitle,
        style: TextStyle(
          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
        ),
      ),
      onTap: () {
        // Navigate to chat screen
      },
    );
  }
}
