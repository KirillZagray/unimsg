import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  final _storage = FlutterSecureStorage();
  bool _isAuthenticated = false;
  String? _phone;

  bool get isAuthenticated => _isAuthenticated;
  String? get phone => _phone;

  AuthProvider() {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await _storage.read(key: 'auth_token');
    _isAuthenticated = token != null;
    notifyListeners();
  }

  Future<void> setAuthenticated(String phone) async {
    _phone = phone;
    _isAuthenticated = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    _isAuthenticated = false;
    _phone = null;
    notifyListeners();
  }
}
