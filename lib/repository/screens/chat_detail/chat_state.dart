import 'chat_message.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool otherUserTyping;

  ChatState({required this.messages, required this.otherUserTyping});

  ChatState copyWith({List<ChatMessage>? messages, bool? otherUserTyping}) {
    return ChatState(
      messages: messages ?? this.messages,
      otherUserTyping: otherUserTyping ?? this.otherUserTyping,
    );
  }
}
