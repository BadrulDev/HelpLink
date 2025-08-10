import 'package:google_sign_in/google_sign_in.dart';

class SignUpModel {
  String firstName = '';
  String lastName = '';
  String email = '';
  String phoneNumber = '';
  String password = '';
  String confirmPassword = '';
  GoogleSignInAccount? currentUser;

  bool validateEmail() {
    // Basic email validation
    return email.contains('@');
  }

  bool validatePassword() {
    // Check if password and confirm password are the same and not empty
    return password.isNotEmpty && password == confirmPassword;
  }
}

class ShelterSignUpModel {
  String firstName;
  String lastName;
  String email;
  String phone;
  String password;
  String confirmPassword;

  ShelterSignUpModel({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.confirmPassword = '',
  });

  // Method to convert the model to a map (for storing or sending to a server)
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'password': password,
      'confirmPassword': confirmPassword,
    };
  }

  // Factory method to create a model from a map (for retrieving data from a server)
  factory ShelterSignUpModel.fromMap(Map<String, dynamic> map) {
    return ShelterSignUpModel(
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      password: map['password'] ?? '',
      confirmPassword: map['confirmPassword'] ?? '',
    );
  }

  // Validate if the required fields are filled out
  bool isValid() {
    return firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        email.isNotEmpty &&
        phone.isNotEmpty &&
        password.isNotEmpty &&
        confirmPassword.isNotEmpty &&
        password == confirmPassword; // Ensure passwords match
  }
}
