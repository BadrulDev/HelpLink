import 'package:google_sign_in/google_sign_in.dart';

class LoginModel {
  String email = '';
  String password = '';

  bool validateEmail() {
    return email.contains('@') && email.contains('.');
  }

  bool validatePassword() {
    return password.length >= 3;
  }
}

class GoogleLoginModel {
  GoogleSignInAccount? currentUser;
}
