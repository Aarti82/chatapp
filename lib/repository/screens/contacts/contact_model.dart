class ContactModel {
  final String userId;
  final String name;
  final String? avatarUrl;
  final String? phone;
  final bool isOnline;
  final String? lastSeenText;
  final int unreadCount;

  const ContactModel({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.phone,
    required this.isOnline,
    this.lastSeenText,
    required this.unreadCount,
  });

  ContactModel copyWith({
    String? userId,
    String? name,
    String? avatarUrl,
    String? phone,
    bool? isOnline,
    String? lastSeenText,
    int? unreadCount,
  }) {
    return ContactModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      isOnline: isOnline ?? this.isOnline,
      lastSeenText: lastSeenText ?? this.lastSeenText,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  // Backend example
  factory ContactModel.fromJson(Map<String, dynamic> j) {
    return ContactModel(
      userId: (j["user_id"] ?? "").toString(),
      name: (j["name"] ?? "").toString(),
      avatarUrl: j["avatar_url"]?.toString(),
      phone: j["phone"]?.toString(),
      isOnline: j["is_online"] == true,
      lastSeenText: j["last_seen_text"]?.toString(),
      unreadCount: (j["unread_count"] is int) ? j["unread_count"] : 0,
    );
  }
}
