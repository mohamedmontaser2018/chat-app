import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';

class RoomsTab extends StatefulWidget {
  const RoomsTab({super.key});

  @override
  State<RoomsTab> createState() => _RoomsTabState();
}

class _RoomsTabState extends State<RoomsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).fetchRooms();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, child) {
        if (chat.isLoading && chat.rooms.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            if (chat.rooms.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      size: 64,
                      color: Theme.of(context).textTheme.labelLarge?.color,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No group rooms joined',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            else
              RefreshIndicator(
                onRefresh: () => chat.fetchRooms(),
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: chat.rooms.length,
                  itemBuilder: (context, index) {
                    final room = chat.rooms[index];
                    final lastMsg = room['lastMessage'];

                    return ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundImage: room['avatar'] != 'group_default.png'
                            ? NetworkImage(
                                'http://10.0.2.2:5000/uploads/${room['avatar']}',
                              )
                            : null,
                        child: room['avatar'] == 'group_default.png'
                            ? const Icon(Icons.group)
                            : null,
                      ),
                      title: Text(
                        room['name'],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        lastMsg != null
                            ? lastMsg['content']
                            : 'No messages yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.share, size: 20),
                        onPressed: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  'Join our group chat "${room['name']}" on ChatApp!',
                            ),
                          );
                        },
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/chat',
                          arguments: {
                            'type': 'room',
                            'id': room['_id'],
                            'name': room['name'],
                          },
                        );
                      },
                    );
                  },
                ),
              ),

            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                backgroundColor: AppTheme.primaryColor,
                onPressed: () {
                  // Navigate to create room
                },
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
