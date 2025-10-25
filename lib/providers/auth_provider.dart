import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final String baseUrl = 'http://10.0.2.2:3000'; // emulator
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null && _token != null;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString('token');
    if (storedToken != null) {
      _token = storedToken;
      final res = await http.get(Uri.parse('$baseUrl/auth/me'), headers: {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json'
      });
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        _currentUser = UserModel.fromJson(json['user']);
      } else {
        _token = null;
        await prefs.remove('token');
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register(String email, String password, String username) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await http.post(Uri.parse('$baseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password, 'username': username}));
      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        _token = data['token'];
        _currentUser = UserModel.fromJson(data['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await http.post(Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _token = data['token'];
        _currentUser = UserModel.fromJson(data['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _currentUser = null;
    _token = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];
    final res = await http.get(Uri.parse('$baseUrl/users?search=${Uri.encodeQueryComponent(query)}'));
    if (res.statusCode == 200) {
      final list = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      return list.map((e) => UserModel.fromJson(e)).toList();
    }
    return [];
  }
}