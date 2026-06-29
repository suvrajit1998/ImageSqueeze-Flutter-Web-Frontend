import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  Map<String, dynamic>? _user;
  String? _error;
  bool _loading = false;

  AuthStatus get status => _status;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;
  bool get loading => _loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _user = await ApiService().getMe();
      _status = AuthStatus.authenticated;
    } catch (_) {
      _status = AuthStatus.unauthenticated;
      await prefs.remove('access_token');
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService().login(email: email, password: password);
      await _saveToken(res['access_token']);
      _user = res['user'];
      _status = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = _parseError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
      String email, String password, String fullName) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await ApiService()
          .register(email: email, password: password, fullName: fullName);
      await _saveToken(res['access_token']);
      _user = res['user'];
      _status = AuthStatus.authenticated;
      _loading = false;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = _parseError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  String _parseError(Exception e) {
    final msg = e.toString();
    if (msg.contains('409')) return 'Email already registered.';
    if (msg.contains('401')) return 'Invalid email or password.';
    if (msg.contains('422')) return 'Please check your inputs.';
    return 'Something went wrong. Try again.';
  }
}
