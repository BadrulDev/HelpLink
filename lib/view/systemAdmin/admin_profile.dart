import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/loginController.dart';
import '../../controller/loginstate.dart';
import '../../model/login_model.dart';
import '../publicUser/homepage.dart';
import 'admin_bottomnavbar.dart';

class UserProfileAdmin extends StatefulWidget {
  final int selectedIconIndex;

  const UserProfileAdmin({super.key, required this.selectedIconIndex});

  @override
  UserProfileAdminState createState() => UserProfileAdminState();
}

class UserProfileAdminState extends State<UserProfileAdmin> {
  late int _selectedIconIndex;
  final LoginController loginController = LoginController(LoginModel());

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  bool _obscurePassword = true;

  // Controllers for the text fields with initial values
  TextEditingController _firstNameController =
  TextEditingController(text: 'Admin');
  TextEditingController _lastNameController =
  TextEditingController(text: 'HelpLink');
  TextEditingController _emailController =
  TextEditingController(text: 'admin1helplink@gmail.com');
  TextEditingController _phoneController =
  TextEditingController(text: '+60123459389');
  TextEditingController _passwordController =
  TextEditingController(text: '********');

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Profile',
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Inter'),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage(
                      'assets/logo.png'), // Replace with your image asset
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin HelpLink',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Personal Information',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter'),
            ),
            const Text(
              'Below is your personal information',
              style: TextStyle(
                  fontSize: 16, color: Colors.grey, fontFamily: 'Inter'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('First Name',
                          style: TextStyle(fontSize: 16, fontFamily: 'Inter')),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _firstNameController, // Bind to controller
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          // HintText is removed here
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Last Name', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _lastNameController, // Bind to controller
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          // HintText is removed here
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Email',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                )),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController, // Bind to controller
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Password',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Inter',
                )),
            const SizedBox(height: 8),
            TextField(
              obscureText: _obscurePassword,
              controller: _passwordController, // Bind to controller
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                hintText: '********',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  try {
                    loginController.logout(loginState);
                  } catch (e) {
                    print('failed to logout');
                  } finally {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const Homepage()),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: const Text(
                  'Log out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdminCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }
}
