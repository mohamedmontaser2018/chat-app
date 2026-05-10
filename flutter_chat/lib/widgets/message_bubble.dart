import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../theme/app_theme.dart';

class MessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isMe;

  const MessageBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final senderName = message['sender']?['name'] ?? 'Unknown';
    final isImage = message['type'] == 'image';
    final timeStr = message['createdAt'];
    final time = timeStr != null ? DateTime.parse(timeStr) : DateTime.now();
    final readBy = (message['readBy'] as List?) ?? [];
    final isReadByOther = isMe && readBy.length > 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isMe) ...[
                CircleAvatar(
                  radius: 12,
                  backgroundImage:
                      message['sender']?['avatar'] != 'default.png' &&
                          message['sender']?['avatar'] != null
                      ? NetworkImage(
                          'http://10.0.2.2:5000/uploads/${message['sender']['avatar']}',
                        )
                      : null,
                  child:
                      message['sender']?['avatar'] == 'default.png' ||
                          message['sender']?['avatar'] == null
                      ? Text(
                          senderName[0].toUpperCase(),
                          style: const TextStyle(fontSize: 10),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                isMe ? 'You' : senderName,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.labelLarge?.color,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeago.format(time, locale: 'en_short'),
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(
                    context,
                  ).textTheme.labelLarge?.color?.withOpacity(0.5),
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                Icon(
                  isReadByOther ? Icons.done_all : Icons.check,
                  size: 14,
                  color: isReadByOther
                      ? Colors.lightBlueAccent
                      : Theme.of(
                          context,
                        ).textTheme.labelLarge?.color?.withOpacity(0.7),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: EdgeInsets.all(isImage ? 4 : 16),
            decoration: BoxDecoration(
              color: isMe ? AppTheme.primaryColor : Theme.of(context).cardColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: isImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      'http://10.0.2.2:5000${message['content']}',
                      fit: BoxFit.cover,
                    ),
                  )
                : Text(
                    message['content'] ?? '',
                    style: TextStyle(
                      color: isMe
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 15,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
