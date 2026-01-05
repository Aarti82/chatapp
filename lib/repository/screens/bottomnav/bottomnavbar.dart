import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../contacts/contactscreen.dart';
import '../chats/chatscreen.dart';
import '../more/morescreen.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  static const _tabKey = 'last_tab_index';

  int currentIndex = 0;

  // 🔔 Unread count (can be updated from API / WebSocket)
  final ValueNotifier<int> unreadChats = ValueNotifier<int>(3);

  final List<Widget> pages = const [
    ContactsScreen(),
    ChatScreen(),
    MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadLastTab();
    _fetchUnreadCount();
  }

  // ---------------------------
  // Persist last selected tab
  // ---------------------------
  Future<void> _loadLastTab() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentIndex = prefs.getInt(_tabKey) ?? 0;
    });
  }

  Future<void> _saveLastTab(int index) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(_tabKey, index);
  }

  // ---------------------------
  // Backend unread count (stub)
  // ---------------------------
  Future<void> _fetchUnreadCount() async {
    // TODO: replace with API / WebSocket
    await Future.delayed(const Duration(seconds: 1));
    unreadChats.value = 5;
  }

  // ---------------------------
  // Android back button
  // ---------------------------
  Future<bool> _onWillPop() async {
    if (currentIndex != 0) {
      setState(() => currentIndex = 0);
      _saveLastTab(0);
      return false;
    }
    return true; // exit app
  }

  // ---------------------------
  // Slide animation
  // ---------------------------
  Widget _buildAnimatedBody() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(animation);

        return SlideTransition(position: offset, child: child);
      },
      child: IndexedStack(
        key: ValueKey(currentIndex),
        index: currentIndex,
        children: pages,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: _buildAnimatedBody(),

        bottomNavigationBar: ValueListenableBuilder<int>(
          valueListenable: unreadChats,
          builder: (context, unread, _) {
            return BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) {
                setState(() => currentIndex = index);
                _saveLastTab(index);

                // Reset badge when opening Chats
                if (index == 1) {
                  unreadChats.value = 0;
                }
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.blue,
              unselectedItemColor: Colors.grey,

              items: [
                const BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.person_2),
                  label: "Contacts",
                ),

                BottomNavigationBarItem(
                  label: "Chats",
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(CupertinoIcons.chat_bubble_2_fill),
                      if (unread > 0)
                        Positioned(
                          right: -6,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Text(
                              unread.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const BottomNavigationBarItem(
                  icon: Icon(Icons.more_horiz),
                  label: "More",
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
