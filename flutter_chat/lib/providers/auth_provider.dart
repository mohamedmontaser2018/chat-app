import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  final ApiService apiService;

  bool _isLoading = false;
  bool _isAuthenticated = false;
  Map<String, dynamic>? _user;
  String? _error;

  AuthProvider({required this.apiService}) {
    checkLoginStatus();
  }

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userDataString = prefs.getString('user_data');

    if (token != null && userDataString != null) {
      _user = json.decode(userDataString);
      _isAuthenticated = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.login(email, password);
      final data = response.data;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token']);

      // Remove token before saving user data
      final userData = Map<String, dynamic>.from(data);
      userData.remove('token');
      await prefs.setString('user_data', json.encode(userData));

      _user = userData;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      if (e is DioException) {
        _error =
            e.response?.data['message'] ?? 'Login failed. Please try again.';
      } else {
        _error = 'An unexpected error occurred.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.register(name, email, password);
      final data = response.data;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token']);

      final userData = Map<String, dynamic>.from(data);
      userData.remove('token');
      await prefs.setString('user_data', json.encode(userData));

      _user = userData;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      if (e is DioException) {
        _error =
            e.response?.data['message'] ??
            'Registration failed. Please try again.';
      } else {
        _error = 'An unexpected error occurred.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithFacebook(String accessToken) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.loginWithFacebook(accessToken);
      final data = response.data;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token']);

      final userData = Map<String, dynamic>.from(data);
      userData.remove('token');
      await prefs.setString('user_data', json.encode(userData));

      _user = userData;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      if (e is DioException) {
        _error = e.response?.data['message'] ?? 'Facebook login failed.';
      } else {
        _error = 'An unexpected error occurred.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');

    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }

  Future<void> updateLocalUser(Map<String, dynamic> updates) async {
    if (_user == null) return;
    _user = {..._user!, ...updates};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', json.encode(_user));
    notifyListeners();
  }
}
