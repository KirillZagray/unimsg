import 'package:flutter/foundation.dart';

class UserProvider with ChangeNotifier {
  bool _isOnboarded = false;
  bool _isLoading = false;
  Map<String, dynamic> _user = {};

  bool get isOnboarded => _isOnboarded;
  Map<String, dynamic> get user => _user;

  void setUser(Map<String, dynamic> data) {
    _user = data;
    _isOnboarded = true;
    notifyListeners();
  }

  void updateProfile(Map<String, dynamic> data) {
    _user.addAll(data);
    notifyListeners();
  }
}
