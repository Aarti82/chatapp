import 'dart:io';
import 'package:chatapp/repository/screens/chat_detail/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatapp/domain/constants/appcolors.dart';
import 'package:chatapp/domain/models/user_model.dart';
import 'package:chatapp/domain/models/message_model.dart';
import 'package:chatapp/services/chat_service.dart';
import 'package:chatapp/services/media_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatDetailScreen extends StatefulWidget {
  final UserModel receiver;

  const ChatDetailScreen({super.key, required this.receiver});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  final MediaService _mediaService = MediaService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _chatRoomId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeChatRoom();
  }

  Future<void> _initializeChatRoom() async {
    try {
      final chatRoomId = await _chatService.getOrCreateChatRoom(widget.receiver.uid);
      setState(() {
        _chatRoomId = chatRoomId;
        _isLoading = false;
      });

      await _chatService.markMessagesAsRead(chatRoomId, widget.receiver.uid);
    } catch (e) {
      print("Error initializing chat room: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _chatRoomId == null) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    try {
      await _chatService.sendMessage(
        chatRoomId: _chatRoomId!,
        receiverId: widget.receiver.uid,
        message: message,
      );

      _scrollToBottom();
    } catch (e) {
      print("Error sending message: $e");
      _showErrorSnackBar("Failed to send message: $e");
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Media handling methods
  Future<void> _pickImageFromGallery() async {
    try {
      final file = await _mediaService.pickImageFromGallery();
      if (file != null && _chatRoomId != null) {
        _showLoadingDialog();
        await _chatService.sendMediaMessage(
          chatRoomId: _chatRoomId!,
          receiverId: widget.receiver.uid,
          file: file,
          type: MessageType.image,
        );
        if (mounted) Navigator.pop(context);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar("Failed to send image: $e");
    }
  }

  Future<void> _takePicture() async {
    try {
      final file = await _mediaService.takePictureWithCamera();
      if (file != null && _chatRoomId != null) {
        _showLoadingDialog();
        await _chatService.sendMediaMessage(
          chatRoomId: _chatRoomId!,
          receiverId: widget.receiver.uid,
          file: file,
          type: MessageType.image,
        );
        if (mounted) Navigator.pop(context);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar("Failed to send image: $e");
    }
  }

  Future<void> _pickDocument() async {
    try {
      final file = await _mediaService.pickDocument();
      if (file != null && _chatRoomId != null) {
        _showLoadingDialog();
        await _chatService.sendMediaMessage(
          chatRoomId: _chatRoomId!,
          receiverId: widget.receiver.uid,
          file: file,
          type: MessageType.document,
        );
        if (mounted) Navigator.pop(context);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar("Failed to send document: $e");
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await _mediaService.pickVideoFromGallery();
      if (file != null && _chatRoomId != null) {
        _showLoadingDialog();
        await _chatService.sendMediaMessage(
          chatRoomId: _chatRoomId!,
          receiverId: widget.receiver.uid,
          file: file,
          type: MessageType.video,
        );
        if (mounted) Navigator.pop(context);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar("Failed to send video: $e");
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Uploading..."),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
          title: const Text("Loading..."),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
      appBar: _buildAppBar(isDark),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _chatService.getMessages(_chatRoomId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No messages yet",
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Send a message to start the conversation",
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == _auth.currentUser!.uid;
                    final showTime = index == 0 ||
                        messages[index - 1]
                                .timestamp
                                .difference(message.timestamp)
                                .inMinutes
                                .abs() >
                            30;

                    // return MessageBubble(
                    //   message: message,
                    //   isMe: isMe,
                    //   showTime: showTime,
                    //   isDark: isDark,
                    //   onLongPress: () => _showMessageOptions(message, isMe),
                    // );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(isDark),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: isDark ? AppColors.scaffolddark : AppColors.scaffoldlight,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(CupertinoIcons.back),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.blue,
            backgroundImage: widget.receiver.photoURL.isNotEmpty
                ? NetworkImage(widget.receiver.photoURL)
                : null,
            child: widget.receiver.photoURL.isEmpty
                ? Text(
                    widget.receiver.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.receiver.displayName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
                  ),
                ),
                Text(
                  "Online",
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            CupertinoIcons.video_camera,
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: Icon(
            CupertinoIcons.phone,
            color: isDark ? AppColors.textdarkmode : AppColors.textlightmode,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildMessageInput(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.containerdarkmode : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.add_circle_outline, color: Colors.blue),
              onPressed: () => _showAttachmentOptions(context),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.scaffolddark : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: "Type a message...",
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.hintdarkmode : AppColors.hintlightmode,
                    ),
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessageOptions(MessageModel message, bool isMe) {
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
              if (isMe && message.type == MessageType.text)
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: const Text("Edit"),
                  onTap: () {
                    Navigator.pop(context);
                    _editMessage(message);
                  },
                ),
              if (isMe)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text("Delete"),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteMessage(message);
                  },
                ),
              if (message.type == MessageType.text)
                ListTile(
                  leading: const Icon(Icons.copy, color: Colors.green),
                  title: const Text("Copy"),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Implement copy to clipboard
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _editMessage(MessageModel message) {
    _messageController.text = message.message;
    // TODO: Implement edit functionality
  }

  void _deleteMessage(MessageModel message) async {
    try {
      await _chatService.deleteMessage(_chatRoomId!, message.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Message deleted")),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar("Failed to delete: $e");
      }
    }
  }

  void _showAttachmentOptions(BuildContext context) {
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
                  "Share",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _attachmentOption(
                      icon: Icons.photo,
                      label: "Gallery",
                      color: Colors.purple,
                      onTap: () {
                        Navigator.pop(context);
                        _pickImageFromGallery();
                      },
                    ),
                    _attachmentOption(
                      icon: Icons.camera_alt,
                      label: "Camera",
                      color: Colors.pink,
                      onTap: () {
                        Navigator.pop(context);
                        _takePicture();
                      },
                    ),
                    _attachmentOption(
                      icon: Icons.insert_drive_file,
                      label: "Document",
                      color: Colors.blue,
                      onTap: () {
                        Navigator.pop(context);
                        _pickDocument();
                      },
                    ),
                    _attachmentOption(
                      icon: Icons.videocam,
                      label: "Video",
                      color: Colors.green,
                      onTap: () {
                        Navigator.pop(context);
                        _pickVideo();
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

  Widget _attachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}