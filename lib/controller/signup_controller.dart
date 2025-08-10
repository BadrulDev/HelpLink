import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import '../model/signup_model.dart';
import 'database.dart';

class SignUpController {
  final SignUpModel model;

  SignUpController(this.model);

  void updateFirstName(String firstName) {
    model.firstName = firstName;
  }

  void updateLastName(String lastName) {
    model.lastName = lastName;
  }

  void updateEmail(String email) {
    model.email = email;
  }

  void updatePhoneNumber(String phoneNumber) {
    model.phoneNumber = phoneNumber;
  }

  void updatePassword(String password) {
    model.password = password;
  }

  void updateConfirmPassword(String confirmPassword) {
    model.confirmPassword = confirmPassword;
  }

  bool isFormValid() {
    return model.validateEmail() && model.validatePassword();
  }

  void setAccount(GoogleSignInAccount? currentUser) {
    model.currentUser = currentUser;
  }

  Future<void> createNewUser() async {
    try {
      await Database().createNewUser(model.firstName,model.lastName,model.email,model.phoneNumber,model.password);
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to update. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occur');
      }
    }
  }

  Future<void> createNewUserGoogle() async {
    List<String>? nameParts = model.currentUser?.displayName?.split(' ');
    String? photoUrl = model.currentUser?.photoUrl;
    Uint8List? bytes;

    if (photoUrl != null) {
      try {
        http.Response response = await http.get(Uri.parse(photoUrl));
        if (response.statusCode == 200) {
          bytes = response.bodyBytes;
        } else {
          print('Failed to load image with status code: ${response.statusCode}');
          throw Exception('Failed to load image');
        }
      } catch (e) {
        print('Error fetching image: $e');
        throw Exception('Error fetching image: $e');
      }
    }

    try {
      if (nameParts != null && nameParts.length >= 2) {
        // Ensure first and last names are trimmed
        String firstName = nameParts.first.trim();
        String lastName = nameParts.last.trim();

        await Database().createNewUserGoogle(firstName, lastName, model.email, bytes);
      } else {
        throw Exception('Invalid name format');
      }
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to update. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occurred: $e');
      }
    }
  }
}
