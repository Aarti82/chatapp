import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp/domain/models/message_model.dart';
import 'package:chatapp/domain/models/chat_room_model.dart';
import 'package:chatapp/services/media_service.dart';


class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get or create chat room between two users
  Future<String> getOrCreateChatRoom(String otherUserId) async {
    final currentUserId = _auth.currentUser!.uid;

    // Create a consistent chat room ID (sorted user IDs)
    final List<String> ids = [currentUserId, otherUserId]..sort();
    final chatRoomId = ids.join('_');

    // Check if chat room exists
    final chatRoomDoc = await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .get();

    if (!chatRoomDoc.exists) {
      // Create new chat room
      await _firestore.collection('chatRooms').doc(chatRoomId).set({
        'users': ids,
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': {currentUserId: 0, otherUserId: 0},
      });
    }

    return chatRoomId;
  }

  // Send a text message
  Future<void> sendMessage({
    required String chatRoomId,
    required String receiverId,
    required String message,
    MessageType type = MessageType.text,
  }) async {
    final currentUser = _auth.currentUser!;
    final timestamp = FieldValue.serverTimestamp();

    // Create message
    final messageData = {
      'senderId': currentUser.uid,
      'receiverId': receiverId,
      'message': message,
      'type': type.toString().split('.').last,
      'timestamp': timestamp,
      'isRead': false,
    };

    // Add message to subcollection
    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(messageData);

    // Update chat room last message
    await _firestore.collection('chatRooms').doc(chatRoomId).update({
      'lastMessage': message,
      'lastMessageTime': timestamp,
      'unreadCount.$receiverId': FieldValue.increment(1),
    });
  }

  // Send media message (image, video, document)
  Future<void> sendMediaMessage({
    required String chatRoomId,
    required String receiverId,
    required File file,
    required MessageType type,
  }) async {
    try {
      final mediaService = MediaService();
      final currentUser = _auth.currentUser!;

      // Determine file type for storage path
      String fileType;
      switch (type) {
        case MessageType.image:
          fileType = 'images';
          break;
        case MessageType.video:
          fileType = 'videos';
          break;
        case MessageType.document:
          fileType = 'documents';
          break;
        default:
          fileType = 'files';
      }

      // Upload file to Firebase Storage
      final fileData = await mediaService.uploadFile(
        file: file,
        chatRoomId: chatRoomId,
        fileType: fileType,
      );

      final timestamp = FieldValue.serverTimestamp();

      // Create message with file URL
      final messageData = {
        'senderId': currentUser.uid,
        'receiverId': receiverId,
        'message': fileData['url'],
        'type': type.toString().split('.').last,
        'timestamp': timestamp,
        'isRead': false,
        'fileName': fileData['fileName'],
        'fileSize': fileData['fileSize'],
      };

      // Add message to Firestore
      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .add(messageData);

      // Update chat room last message
      String lastMessageText;
      switch (type) {
        case MessageType.image:
          lastMessageText = '📷 Photo';
          break;
        case MessageType.video:
          lastMessageText = '🎥 Video';
          break;
        case MessageType.document:
          lastMessageText = '📄 Document';
          break;
        default:
          lastMessageText = '📎 File';
      }

      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'lastMessage': lastMessageText,
        'lastMessageTime': timestamp,
        'unreadCount.$receiverId': FieldValue.increment(1),
      });
    } catch (e) {
      print("❌ Error sending media message: $e");
      throw Exception("Failed to send media: $e");
    }
  }

  // Get messages stream
  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return MessageModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatRoomId, String otherUserId) async {
    final currentUserId = _auth.currentUser!.uid;

    // Get unread messages
    final unreadMessages = await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .where('receiverId', isEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    // Batch update
    final batch = _firestore.batch();
    for (var doc in unreadMessages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();

    // Reset unread count
    await _firestore.collection('chatRooms').doc(chatRoomId).update({
      'unreadCount.$currentUserId': 0,
    });
  }

  // Get all chat rooms for current user
  Stream<List<ChatRoomModel>> getChatRooms() {
    final currentUserId = _auth.currentUser!.uid;

    return _firestore
        .collection('chatRooms')
        .where('users', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ChatRoomModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // Delete a message
  Future<void> deleteMessage(String chatRoomId, String messageId) async {
    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  // Update a message
  Future<void> updateMessage(
    String chatRoomId,
    String messageId,
    String newMessage,
  ) async {
    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .update({
          'message': newMessage,
          'isEdited': true,
          'editedAt': FieldValue.serverTimestamp(),
        });
  }
}
