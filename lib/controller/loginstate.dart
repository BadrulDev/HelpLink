import 'package:flutter/foundation.dart';

class LoginState extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isSAdmin = false;
  String _loggedUserid = "";
  String _loggedShelterid = "";

  bool get isLoggedIn => _isLoggedIn;

  bool get isSAdmin => _isSAdmin;

  String get loggedUserid => _loggedUserid;

  String get loggedShelterid => _loggedShelterid;

  void updateLoginStatus(bool status) {
    _isLoggedIn = status;
    notifyListeners();
  }

  void updateAdminStatus(bool status) {
    _isSAdmin = status;
    notifyListeners();
  }

  void loggedUserId(String userId) {
    _loggedUserid = userId;
    notifyListeners();
  }

  void loggedShelterId(String shelterId) {
    _loggedShelterid = shelterId;
    notifyListeners();
  }
}
