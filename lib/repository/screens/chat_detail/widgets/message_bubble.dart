import 'package:flutter/material.dart';
import '../chat_message.dart';
import 'seen_ticks.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;

    final bubbleColor = isMe
        ? const Color(0xFF2563EB)
        : Colors.white.withOpacity(0.06);
    final textColor = Colors.white;
    final timeColor = Colors.white.withOpacity(0.65);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: EdgeInsets.only(
          left: isMe ? 60 : 12,
          right: isMe ? 12 : 60,
          top: 6,
          bottom: 6,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(color: textColor, fontSize: 14.5, height: 1.2),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _fmtTime(message.time),
                  style: TextStyle(color: timeColor, fontSize: 11),
                ),
                if (isMe) ...[
                  const SizedBox(width: 6),
                  SeenTicks(
                    status: message.status,
                    normalColor: Colors.white.withOpacity(0.75),
                    seenColor: Colors.white, // or Colors.lightBlueAccent
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtTime(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    final ampm = t.hour >= 12 ? "PM" : "AM";
    return "$h:$m $ampm";
  }
}
