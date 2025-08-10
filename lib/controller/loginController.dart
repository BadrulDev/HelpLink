import 'dart:math';

import '../model/login_model.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'database.dart';
import 'loginstate.dart';

class LoginController {
  final LoginModel model;

  LoginController(this.model);

  bool isEmailValid() {
    return model.validateEmail();
  }

  bool isPasswordValid() {
    return model.validatePassword();
  }

  void setEmail(String email) {
    model.email = email;
  }

  void setPassword(String password) {
    model.password = password;
  }

  Future<List<Map<String, dynamic>>> login(LoginState loginState) async {
    if (!isEmailValid()) {
      throw Exception('Invalid email format.');
    }
    if (!isPasswordValid()) {
      throw Exception('Password does not meet requirements.');
    }
    try {
      List<Map<String, dynamic>> userLogin = await Database().loginCheck(model.email, model.password);
      if (userLogin.isEmpty) {
        throw Exception('Invalid email or password. No matching user found.');
      } else {
        loginState.updateLoginStatus(true);
        loginState.loggedUserId(userLogin[0]['userid'].toString());
      }
      return userLogin;
    } catch (e) {
      if (e.toString().contains('Database connection or query failed')) {
        throw Exception('Database connection failed. Please try again later.');
      } else {
        throw Exception(e);
      }
    }
  }

  Future<List<Map<String, dynamic>>> loginSAdmin(LoginState loginState) async {
    if (!isEmailValid()) {
      throw Exception('Invalid email format.');
    }
    if (!isPasswordValid()) {
      throw Exception('Password does not meet requirements.');
    }
    try {
      List<Map<String, dynamic>> adminLogin =
          await Database().loginCheckSAdmin(model.email, model.password);
      bool hasNullValue =
          adminLogin.any((map) => map.values.any((value) => value == null));
      if (adminLogin.isEmpty || !adminLogin.isNotEmpty) {
        throw Exception('Invalid email or password. No matching user found.');
      } else if (hasNullValue) {
        throw Exception('Invalid email or password. No matching user found.');
      } else {
        loginState.updateLoginStatus(true);
        loginState.updateAdminStatus(true);
        loginState.loggedUserId(adminLogin[0]['userid'].toString());
        loginState.loggedShelterId(adminLogin[0]['shelterid'].toString());
      }
      return adminLogin;
    } catch (e) {
      if (e.toString().contains('Database connection or query failed')) {
        throw Exception('Database connection failed. Please try again later.');
      } else {
        throw Exception('Invalid email or password. No matching user found.');
      }
    }
  }

  Future<void> logout(LoginState loginState) async {
    loginState.updateLoginStatus(false);
    loginState.updateAdminStatus(false);
    loginState.loggedUserId('');
    loginState.loggedShelterId('');
  }
}

class GoogleLoginController {
  final GoogleLoginModel gmodel;

  GoogleLoginController(this.gmodel);

  void setAccount(GoogleSignInAccount? currentUser) {
    gmodel.currentUser = currentUser;
  }

  GoogleSignInAccount? getAccount() {
    return gmodel.currentUser;
  }

  Future<void> handleSignIn(LoginState loginState) async {
    try {
      GoogleSignInAccount? account = await googleSignIn.signIn();
      setAccount(account);
    } catch (error) {
      throw Exception('Error signing in: $error');
    }
  }

  Future<List<Map<String, dynamic>>> glogin(LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userLogin = await Database().loginCheckGoogle(gmodel.currentUser!.email);
      if (userLogin.isEmpty) {
        throw Exception('Invalid email or password. No matching user found.');
      } else {
        loginState.updateLoginStatus(true);
        loginState.loggedUserId(userLogin[0]['userid'].toString());
      }
      return userLogin;
    } catch (e) {
      if (e.toString().contains('Database connection or query failed')) {
        throw Exception('Database connection failed. Please try again later.');
      } else {
        throw Exception(e);
      }
    }
  }

  Future<List<Map<String, dynamic>>> loginSAdmin(LoginState loginState) async {
    try {
      List<Map<String, dynamic>> adminLogin =
      await Database().loginCheckSAdminGoogle(gmodel.currentUser!.email);
      bool hasNullValue = adminLogin.any((map) => map.values.any((value) => value == null));
      if (adminLogin.isEmpty || !adminLogin.isNotEmpty) {
        throw Exception('No matching user found.');
      } else if (hasNullValue) {
        throw Exception('No matching user found.');
      } else {
        loginState.updateLoginStatus(true);
        loginState.updateAdminStatus(true);
        loginState.loggedUserId(adminLogin[0]['userid'].toString());
        loginState.loggedShelterId(adminLogin[0]['shelterid'].toString());
      }
      return adminLogin;
    } catch (e) {
      if (e.toString().contains('Database connection or query failed')) {
        throw Exception('Database connection failed. Please try again later.');
      } else {
        throw Exception('Invalid email or password. No matching user found.');
      }
    }
  }

  Future<void> handleSignOut(LoginState loginState) async {
    try {
      await googleSignIn.signOut();
      setAccount(null);
      loginState.updateLoginStatus(false);
      loginState.updateAdminStatus(false);
    } catch (error) {
      print('Error signing out: $error');
    }
  }

  final GoogleSignIn googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );
}
