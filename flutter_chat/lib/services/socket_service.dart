import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';

class SocketService {
  late IO.Socket socket;
  // Use 10.0.2.2 for Android emulator accessing localhost
  static const String serverUrl = 'http://10.0.2.2:5000';

  // Callbacks
  Function(dynamic)? onMessageReceived;
  Function(dynamic)? onTyping;
  Function(dynamic)? onStopTyping;
  Function(String)? onUserOnline;
  Function(String)? onUserOffline;
  Function(dynamic)? onMessageRead;

  void connect(String userId) {
    socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      debugPrint('Connected to Socket.IO Server');
      socket.emit('setup', userId);
    });

    socket.on('message received', (data) {
      if (onMessageReceived != null) {
        onMessageReceived!(data);
      }
    });

    socket.on('typing', (user) {
      if (onTyping != null) onTyping!(user);
    });

    socket.on('stop typing', (_) {
      if (onStopTyping != null) onStopTyping!(null);
    });

    socket.on('user online', (id) {
      if (onUserOnline != null) onUserOnline!(id.toString());
    });

    socket.on('user offline', (id) {
      if (onUserOffline != null) onUserOffline!(id.toString());
    });

    socket.on('message read', (data) {
      if (onMessageRead != null) onMessageRead!(data);
    });

    socket.onDisconnect((_) => debugPrint('Disconnected from Socket.IO'));
  }

  void joinChat(String roomId) {
    socket.emit('join chat', roomId);
  }

  void leaveChat(String roomId) {
    // optional: add logic in backend
  }

  void emitTyping(String roomId, String userId) {
    socket.emit('typing', {'room': roomId, 'user': userId});
  }

  void emitStopTyping(String roomId) {
    socket.emit('stop typing', roomId);
  }

  void emitMessage(Map<String, dynamic> messageData) {
    socket.emit('new message', messageData);
  }

  void emitMessageRead(Map<String, dynamic> data) {
    socket.emit('message read', data);
  }

  void disconnect() {
    socket.disconnect();
  }
}
