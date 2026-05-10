import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Map localhost correctly per platform:
  // - Android emulator: 10.0.2.2
  // - Web/iOS/desktop: localhost
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:5000/api';
    return 'http://localhost:5000/api';
  }
  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        receiveTimeout: const Duration(seconds: 15),
        connectTimeout: const Duration(seconds: 15),
      ),
    );

    // Request interceptor for Auth Token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // Handle global errors here if needed
          return handler.next(error);
        },
      ),
    );
  }

  // Auth Methods
  Future<Response> login(String email, String password) async {
    return await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
  }

  Future<Response> loginWithFacebook(String accessToken) async {
    return await _dio.post(
      '/auth/facebook',
      data: {'accessToken': accessToken},
    );
  }

  Future<Response> register(String name, String email, String password) async {
    return await _dio.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
  }

  // Users Methods
  Future<Response> getUsers() async {
    return await _dio.get('/users');
  }

  Future<Response> updateThemePreference(String themePreference) async {
    return await _dio.put(
      '/users/preferences/theme',
      data: {'themePreference': themePreference},
    );
  }

  // Rooms Methods
  Future<Response> getRooms() async {
    return await _dio.get('/rooms');
  }

  Future<Response> createRoom(
    String name,
    String description,
    List<String> memberIds,
  ) async {
    return await _dio.post(
      '/rooms',
      data: {'name': name, 'description': description, 'memberIds': memberIds},
    );
  }

  // Conversations Methods
  Future<Response> getConversations() async {
    return await _dio.get('/conversations');
  }

  Future<Response> startConversation(String targetUserId) async {
    return await _dio.post(
      '/conversations',
      data: {'targetUserId': targetUserId},
    );
  }

  // Messages Methods
  Future<Response> getMessages(String type, String id) async {
    return await _dio.get('/messages/$type/$id');
  }

  // Actually sending message is via socket, but we also have a REST endpoint for fallback/history update
  Future<Response> sendMessage({
    required String content,
    String type = 'text',
    String? roomId,
    String? conversationId,
  }) async {
    return await _dio.post(
      '/messages',
      data: {
        'content': content,
        'type': type,
        'roomId': roomId,
        'conversationId': conversationId,
      },
    );
  }

  Future<Response> markMessageRead(String messageId) async {
    return await _dio.post('/messages/$messageId/read');
  }

  // E-commerce methods
  Future<Response> getProducts() async {
    return await _dio.get('/products');
  }

  Future<Response> getMyCart() async {
    return await _dio.get('/carts/me');
  }

  Future<Response> addToCart(String productId, {int quantity = 1}) async {
    return await _dio.post(
      '/carts/items',
      data: {'productId': productId, 'quantity': quantity},
    );
  }

  Future<Response> checkout({
    String shippingAddress = '',
    String paymentMethod = 'cash',
  }) async {
    return await _dio.post(
      '/orders/checkout',
      data: {
        'shippingAddress': shippingAddress,
        'paymentMethod': paymentMethod,
      },
    );
  }

  Future<Response> getOrders() async {
    return await _dio.get('/orders');
  }

  // Upload Method
  Future<Response> uploadImage(File file) async {
    String fileName = file.path.split('/').last;
    FormData formData = FormData.fromMap({
      "document": await MultipartFile.fromFile(file.path, filename: fileName),
    });
    return await _dio.post('/upload', data: formData);
  }
}
