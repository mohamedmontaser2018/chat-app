import 'dart:async';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}


class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  late ConfettiController _confettiController;
  late Map<String, dynamic> args;
  Timer? _typingDebounce;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(
        context,
        listen: false,
      ).fetchMessages(args['type'], args['id']);
    });
  }

  @override
  void dispose() {
    final provider = Provider.of<ChatProvider>(context, listen: false);
    provider.emitStopTyping();
    provider.leaveRoom(args['id']);
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _confettiController.dispose();
    _typingDebounce?.cancel();
    // In a real app we might leave the socket room here, but let's keep it simple
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    _msgCtrl.clear();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.emitStopTyping();
    chatProvider.sendMessage(
      text,
      roomId: args['type'] == 'room' ? args['id'] : null,
      conversationId: args['type'] == 'conversation' ? args['id'] : null,
    );
    
    // Play confetti explosion!
    _confettiController.play();
    
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    final myUserId = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).user?['_id'];

    return Scaffold(
      appBar: AppBar(title: Text(args['name'])),
      body: SafeArea(
        child: Consumer<ChatProvider>(
          builder: (context, chat, child) {
            // Auto scroll when new messages arrive
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _scrollToBottom(),
            );

            return Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: chat.isLoading && chat.messages.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              children: [
                                Expanded(
                                  child: ListView.builder(
                                    controller: _scrollCtrl,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    itemCount: chat.messages.length,
                                    itemBuilder: (context, index) {
                                      final msg = chat.messages[index];
                                      final isMe = msg['sender']['_id'] == myUserId;
                                      return MessageBubble(message: msg, isMe: isMe);
                                    },
                                  ),
                                ),
                                if (chat.typingUserId != null)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Typing...',
                                        style: TextStyle(
                                          color: Theme.of(context).textTheme.labelLarge?.color,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    _buildMessageInput(),
                  ],
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    shouldLoop: false,
                    colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file),
            color: Theme.of(context).textTheme.labelLarge?.color,
            onPressed: () {
              // Handle image/file picker logic here
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _msgCtrl,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
              onChanged: (value) {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final userId = auth.user?['_id']?.toString();
                if (userId == null) return;
                final chat = Provider.of<ChatProvider>(context, listen: false);
                if (value.trim().isNotEmpty) {
                  chat.emitTyping(userId);
                  _typingDebounce?.cancel();
                  _typingDebounce = Timer(const Duration(milliseconds: 900), () {
                    chat.emitStopTyping();
                  });
                } else {
                  chat.emitStopTyping();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
