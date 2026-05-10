import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/chat_provider.dart';
import '../../services/api_service.dart';

class ContactsTab extends StatefulWidget {
  const ContactsTab({super.key});

  @override
  State<ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<ContactsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).fetchUsers();
    });
  }

  void _startChat(String userId, String userName) async {
    final api = ApiService(); // Use from context if you want
    try {
      final res = await api.startConversation(userId);
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/chat',
          arguments: {
            'type': 'conversation',
            'id': res.data['_id'],
            'name': userName,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to start chat: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, child) {
        if (chat.isLoading && chat.users.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (chat.users.isEmpty) {
          return const Center(child: Text('No contacts found'));
        }

        return RefreshIndicator(
          onRefresh: () => chat.fetchUsers(),
          child: ListView.builder(
            itemCount: chat.users.length,
            itemBuilder: (context, index) {
              final user = chat.users[index];
              return ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: user['avatar'] != 'default.png'
                          ? NetworkImage(
                              'http://10.0.2.2:5000/uploads/${user['avatar']}',
                            )
                          : null,
                      child: user['avatar'] == 'default.png'
                          ? Text(user['name'][0].toUpperCase())
                          : null,
                    ),
                    if (user['isOnline'] == true)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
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
                  user['name'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  user['email'],
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.share, size: 20),
                      onPressed: () {
                        Share.share(
                          "Hey! Join me on ChatApp and let's connect. My email is ${user['email']}",
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline),
                      onPressed: () => _startChat(user['_id'], user['name']),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
