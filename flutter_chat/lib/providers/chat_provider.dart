import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

class ChatProvider with ChangeNotifier {
  final ApiService apiService;
  final SocketService socketService;

  List<dynamic> _conversations = [];
  List<dynamic> _rooms = [];
  List<dynamic> _messages = [];
  List<dynamic> _users = [];
  List<dynamic> _products = [];
  Map<String, dynamic>? _cart;
  List<dynamic> _orders = [];
  String? _typingUserId;
  String? _activeChatId;
  String? _activeChatType;

  bool _isLoading = false;
  String? _error;

  ChatProvider({required this.apiService, required this.socketService}) {
    _setupSocketListeners();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<dynamic> get conversations => _conversations;
  List<dynamic> get rooms => _rooms;
  List<dynamic> get messages => _messages;
  List<dynamic> get users => _users;
  List<dynamic> get products => _products;
  Map<String, dynamic>? get cart => _cart;
  List<dynamic> get orders => _orders;
  String? get typingUserId => _typingUserId;
  String? get activeChatId => _activeChatId;
  String? get activeChatType => _activeChatType;

  void _setupSocketListeners() {
    socketService.onMessageReceived = (data) {
      _messages.add(data);
      notifyListeners();
    };

    socketService.onTyping = (data) {
      // Handle typing indicator (could update a specific room's state)
    };

    socketService.onStopTyping = (_) {
      _typingUserId = null;
      notifyListeners();
    };

    socketService.onUserOnline = (userId) {
      // Update user online status
      int index = _users.indexWhere((u) => u['_id'] == userId);
      if (index != -1) {
        _users[index]['isOnline'] = true;
        notifyListeners();
      }
    };

    socketService.onUserOffline = (userId) {
      int index = _users.indexWhere((u) => u['_id'] == userId);
      if (index != -1) {
        _users[index]['isOnline'] = false;
        _users[index]['lastSeen'] = DateTime.now().toIso8601String();
        notifyListeners();
      }
    };

    socketService.onTyping = (userId) {
      _typingUserId = userId?.toString();
      notifyListeners();
    };

    socketService.onMessageRead = (data) {
      final messageId = data['messageId']?.toString();
      if (messageId == null) return;
      final idx = _messages.indexWhere((m) => m['_id']?.toString() == messageId);
      if (idx == -1) return;

      final currentReadBy = List<Map<String, dynamic>>.from(
        (_messages[idx]['readBy'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)),
      );
      final readerId = data['userId']?.toString();
      if (readerId == null) return;
      final exists = currentReadBy.any((entry) => entry['user']?.toString() == readerId);
      if (!exists) {
        currentReadBy.add({
          'user': readerId,
          'readAt': DateTime.now().toIso8601String(),
        });
        _messages[idx]['readBy'] = currentReadBy;
        notifyListeners();
      }
    };
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await apiService.getUsers();
      _users = res.data;
    } catch (e) {
      _error = 'Failed to load users';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchConversations() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await apiService.getConversations();
      _conversations = res.data;
    } catch (e) {
      _error = 'Failed to load conversations';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchRooms() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await apiService.getRooms();
      _rooms = res.data;
    } catch (e) {
      _error = 'Failed to load rooms';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMessages(String type, String id) async {
    _isLoading = true;
    _messages = [];
    _typingUserId = null;
    _activeChatType = type;
    _activeChatId = id;
    notifyListeners();
    try {
      final res = await apiService.getMessages(type, id);
      _messages = res.data;

      // Join socket room
      socketService.joinChat(id);

      // Mark unread incoming messages as read
      for (final msg in _messages) {
        final senderId = msg['sender']?['_id']?.toString();
        if (senderId == null) continue;
        await markMessageRead(msg['_id'].toString(), emitSocket: false);
      }
    } catch (e) {
      _error = 'Failed to load messages';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage(
    String content, {
    String type = 'text',
    String? roomId,
    String? conversationId,
  }) async {
    try {
      final res = await apiService.sendMessage(
        content: content,
        type: type,
        roomId: roomId,
        conversationId: conversationId,
      );

      final newMsg = res.data;
      _messages.add(newMsg);
      notifyListeners();

      // Emit over socket
      newMsg['room'] = roomId; // for socket
      newMsg['conversation'] = conversationId;
      socketService.emitMessage(newMsg);

      // Mark own message as read by self for local status consistency
      await markMessageRead(newMsg['_id'].toString());
    } catch (e) {
      _error = 'Failed to send message';
      notifyListeners();
    }
  }

  void leaveRoom(String id) {
    socketService.leaveChat(id);
    _messages = [];
    _typingUserId = null;
    _activeChatId = null;
    _activeChatType = null;
    notifyListeners();
  }

  void emitTyping(String userId) {
    if (_activeChatId == null) return;
    socketService.emitTyping(_activeChatId!, userId);
  }

  void emitStopTyping() {
    if (_activeChatId == null) return;
    socketService.emitStopTyping(_activeChatId!);
  }

  Future<void> markMessageRead(String messageId, {bool emitSocket = true}) async {
    try {
      final res = await apiService.markMessageRead(messageId);
      final updated = res.data;
      final idx = _messages.indexWhere((m) => m['_id']?.toString() == messageId);
      if (idx != -1) {
        _messages[idx] = updated;
        notifyListeners();
      }
      if (emitSocket && _activeChatId != null) {
        socketService.emitMessageRead({
          'messageId': messageId,
          'room': _activeChatType == 'room' ? _activeChatId : null,
          'conversation': _activeChatType == 'conversation' ? _activeChatId : null,
          'userId': updated['readBy']?[updated['readBy'].length - 1]?['user']?.toString(),
        });
      }
    } catch (_) {
      // Silent fail for read receipts
    }
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await apiService.getProducts();
      _products = res.data;
    } catch (e) {
      _error = 'Failed to load products';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCart() async {
    try {
      final res = await apiService.getMyCart();
      _cart = Map<String, dynamic>.from(res.data);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    try {
      final res = await apiService.addToCart(productId, quantity: quantity);
      _cart = Map<String, dynamic>.from(res.data);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add to cart';
      notifyListeners();
    }
  }

  Future<void> checkout({String shippingAddress = ''}) async {
    try {
      await apiService.checkout(shippingAddress: shippingAddress);
      await fetchCart();
      await fetchOrders();
    } catch (e) {
      _error = 'Checkout failed';
      notifyListeners();
    }
  }

  Future<void> fetchOrders() async {
    try {
      final res = await apiService.getOrders();
      _orders = res.data;
      notifyListeners();
    } catch (_) {}
  }
}
