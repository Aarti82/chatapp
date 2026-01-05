import 'package:flutter/material.dart';
import '../chat_message.dart';

class SeenTicks extends StatelessWidget {
  final MessageStatus status;
  final Color seenColor;
  final Color normalColor;

  const SeenTicks({
    super.key,
    required this.status,
    required this.seenColor,
    required this.normalColor,
  });

  @override
  Widget build(BuildContext context) {
    if (status == MessageStatus.sent) {
      return Icon(Icons.check, size: 16, color: normalColor);
    }
    if (status == MessageStatus.delivered) {
      return Icon(Icons.done_all, size: 16, color: normalColor);
    }
    return Icon(Icons.done_all, size: 16, color: seenColor);
  }
}
