import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';

class ConversationsTab extends StatefulWidget {
  const ConversationsTab({super.key});

  @override
  State<ConversationsTab> createState() => _ConversationsTabState();
}

class _ConversationsTabState extends State<ConversationsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).fetchConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, child) {
        if (chat.isLoading && chat.conversations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (chat.conversations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 64,
                  color: Theme.of(context).textTheme.labelLarge?.color,
                ),
                const SizedBox(height: 16),
                Text(
                  'No conversations yet',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  'Go to contacts to start chatting',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          );
        }

        final myUserId = Provider.of<AuthProvider>(
          context,
          listen: false,
        ).user?['_id'];

        return RefreshIndicator(
          onRefresh: () => chat.fetchConversations(),
          child: ListView.builder(
            itemCount: chat.conversations.length,
            itemBuilder: (context, index) {
              final conv = chat.conversations[index];
              // Find the other participant
              final otherUser = (conv['participants'] as List).firstWhere(
                (p) => p['_id'] != myUserId,
                orElse: () => null,
              );

              if (otherUser == null) return const SizedBox.shrink();

              final lastMsg = conv['lastMessage'];
              final time = lastMsg != null
                  ? DateTime.parse(lastMsg['createdAt'])
                  : null;

              return ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: otherUser['avatar'] != 'default.png'
                          // Mocking server URL for image:
                          ? NetworkImage(
                              'http://10.0.2.2:5000/uploads/${otherUser['avatar']}',
                            )
                          : null,
                      child: otherUser['avatar'] == 'default.png'
                          ? Text(otherUser['name'][0].toUpperCase())
                          : null,
                    ),
                    if (otherUser['isOnline'] == true)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  otherUser['name'],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  lastMsg != null ? lastMsg['content'] : 'Start a conversation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: time != null
                    ? Text(
                        '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(fontSize: 12),
                      )
                    : null,
                onTap: () {
                  // Navigate to chat screen
                  Navigator.pushNamed(
                    context,
                    '/chat',
                    arguments: {
                      'type': 'conversation',
                      'id': conv['_id'],
                      'name': otherUser['name'],
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
