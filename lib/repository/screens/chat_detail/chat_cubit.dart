import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_message.dart';
import 'chat_state.dart';
import '../chats/chat_socket_service.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this.socket)
    : super(ChatState(messages: _seed(), otherUserTyping: false)) {
    _sub = socket.typingStream.listen((typing) {
      emit(state.copyWith(otherUserTyping: typing));
    });
  }

  final ChatSocketService socket;
  StreamSubscription<bool>? _sub;

  static List<ChatMessage> _seed() {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: "1",
        text: "Good morning, did you sleep well?",
        isMe: false,
        time: now.subtract(const Duration(minutes: 12)),
        status: MessageStatus.seen,
      ),
      ChatMessage(
        id: "2",
        text: "Yes 😄 you?",
        isMe: true,
        time: now.subtract(const Duration(minutes: 10)),
        status: MessageStatus.seen,
      ),
      ChatMessage(
        id: "3",
        text: "Aight, noted",
        isMe: false,
        time: now.subtract(const Duration(minutes: 5)),
        status: MessageStatus.delivered,
      ),
    ];
  }

  void sendMessage(String text) {
    final msg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text.trim(),
      isMe: true,
      time: DateTime.now(),
      status: MessageStatus.sent,
    );

    emit(state.copyWith(messages: [...state.messages, msg]));

    // simulate delivered -> seen
    _simulateStatusProgress(msg.id);
  }

  void _simulateStatusProgress(String messageId) async {
    await Future.delayed(const Duration(milliseconds: 900));
    _updateStatus(messageId, MessageStatus.delivered);

    await Future.delayed(const Duration(milliseconds: 900));
    _updateStatus(messageId, MessageStatus.seen);
  }

  void _updateStatus(String id, MessageStatus status) {
    final updated = state.messages.map((m) {
      if (m.id == id) return m.copyWith(status: status);
      return m;
    }).toList();
    emit(state.copyWith(messages: updated));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    socket.dispose();
    return super.close();
  }
}
