import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/domain/models/call_model.dart'; // ✅ Import the model
import 'package:chatapp/services/user_service.dart';

class CallsScreen extends StatefulWidget {
  const CallsScreen({super.key});

  @override
  State<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends State<CallsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final UserService _userService = UserService();

  // Sample call data - Replace with Firebase data later
  final List<CallModel> _allCalls = [
    CallModel(
      name: "Ahmad Syarif",
      image: "https://i.pravatar.cc/150?img=10",
      date: "17 Aug 2025",
      time: "09:30 AM",
      callType: CallType.outgoing,
      mediaType: MediaType.audio,
      isMissed: false,
    ),
    CallModel(
      name: "Nina Greer",
      image: "https://i.pravatar.cc/150?img=20",
      date: "17 Aug 2025",
      time: "09:30 AM",
      callType: CallType.incoming,
      mediaType: MediaType.audio,
      isMissed: false,
    ),
    CallModel(
      name: "Four Team",
      isGroup: true,
      groupImages: [
        "https://i.pravatar.cc/150?img=30",
        "https://i.pravatar.cc/150?img=31",
      ],
      date: "17 Aug 2025",
      time: "",
      callType: CallType.outgoing,
      mediaType: MediaType.video,
      isMissed: false,
    ),
    CallModel(
      name: "Ahmad Syarif",
      image: "https://i.pravatar.cc/150?img=10",
      date: "17 Aug 2025",
      time: "09:30 AM",
      callType: CallType.incoming,
      mediaType: MediaType.audio,
      isMissed: false,
    ),
    CallModel(
      name: "Ahmad Syarif",
      image: "https://i.pravatar.cc/150?img=10",
      date: "17 Aug 2025",
      time: "09:30 AM",
      callType: CallType.outgoing,
      mediaType: MediaType.video,
      isMissed: false,
    ),
    CallModel(
      name: "Sarah Johnson",
      image: "https://i.pravatar.cc/150?img=32",
      date: "16 Aug 2025",
      time: "08:15 PM",
      callType: CallType.incoming,
      mediaType: MediaType.video,
      isMissed: true,
    ),
    CallModel(
      name: "Mike Wilson",
      image: "https://i.pravatar.cc/150?img=33",
      date: "16 Aug 2025",
      time: "07:45 PM",
      callType: CallType.outgoing,
      mediaType: MediaType.audio,
      isMissed: false,
    ),
  ];

  late List<CallModel> _recentCalls;
  late List<CallModel> _missedCalls;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _recentCalls = _allCalls;
    _missedCalls = _allCalls.where((call) => call.isMissed).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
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
          "Calls",
          style: TextStyle(
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.search,
              color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
            ),
            onPressed: () {
              // TODO: Implement search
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue,
          labelColor: Colors.blue,
          unselectedLabelColor: isDark
              ? AppColors.hintdarkmode
              : AppColors.hintlightmode,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Missed"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCallsList(isDark, _recentCalls),
          _buildCallsList(isDark, _missedCalls),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNewCallDialog(context);
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add_call, color: Colors.white),
      ),
    );
  }

  Widget _buildCallsList(bool isDark, List<CallModel> calls) {
    if (calls.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.call_end,
              size: 80,
              color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
            ),
            const SizedBox(height: 16),
            Text(
              "No calls yet",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textdarkmode
                    : AppColors.textlightmode,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Make your first call",
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.hintdarkmode
                    : AppColors.hintlightmode,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: calls.length,
      itemBuilder: (context, index) {
        return CallTile(call: calls[index], isDark: isDark);
      },
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.clear_all),
                title: const Text("Clear call log"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text("Call settings"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNewCallDialog(BuildContext context) {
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
                const Text(
                  "New Call",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.call, color: Colors.blue),
                  ),
                  title: const Text("Voice Call"),
                  subtitle: const Text("Make a voice call"),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.videocam, color: Colors.green),
                  ),
                  title: const Text("Video Call"),
                  subtitle: const Text("Make a video call"),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.group_add, color: Colors.purple),
                  ),
                  title: const Text("Group Call"),
                  subtitle: const Text("Start a group call"),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// Call Tile Component
// ==========================================
class CallTile extends StatelessWidget {
  final CallModel call;
  final bool isDark;

  const CallTile({super.key, required this.call, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.containerdarkmode : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!call.isGroup)
                      Icon(
                        call.callType == CallType.incoming
                            ? Icons.call_received
                            : Icons.call_made,
                        size: 16,
                        color: call.isMissed
                            ? Colors.red
                            : (call.callType == CallType.incoming
                                  ? Colors.green
                                  : Colors.blue),
                      ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        call.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textdarkmode
                              : AppColors.textlightmode,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: isDark
                          ? AppColors.hintdarkmode
                          : AppColors.hintlightmode,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      call.time.isEmpty
                          ? call.date
                          : "${call.date} | ${call.time}",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.hintdarkmode
                            : AppColors.hintlightmode,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (call.isGroup && call.time.isEmpty)
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.withOpacity(0.1),
                foregroundColor: Colors.blue,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
              ),
              child: const Text(
                "Start",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          else
            IconButton(
              onPressed: () => _makeCall(context),
              icon: Icon(
                call.mediaType == MediaType.video ? Icons.videocam : Icons.call,
                color: call.mediaType == MediaType.video
                    ? Colors.green
                    : Colors.blue,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    if (call.isGroup) {
      return Stack(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue,
            backgroundImage: call.groupImages!.isNotEmpty
                ? NetworkImage(call.groupImages![0])
                : null,
          ),
          if (call.groupImages!.length > 1)
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.purple,
                backgroundImage: NetworkImage(call.groupImages![1]),
              ),
            ),
        ],
      );
    }

    return Stack(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.blue,
          backgroundImage: call.image != null
              ? NetworkImage(call.image!)
              : null,
          child: call.image == null
              ? Text(
                  call.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                )
              : null,
        ),
        if (!call.isMissed)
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
                  color: isDark ? AppColors.scaffolddark : Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _makeCall(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Calling ${call.name}..."),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
