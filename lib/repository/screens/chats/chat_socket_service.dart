import 'dart:async';

/// FRONTEND-ONLY STUB.
/// Later you can replace this with real WebSocket.
class ChatSocketService {
  final _typingController = StreamController<bool>.broadcast();

  Stream<bool> get typingStream => _typingController.stream;

  void simulateTyping(bool typing) {
    _typingController.add(typing);
  }

  void dispose() {
    _typingController.close();
  }
}
