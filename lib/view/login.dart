import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'alert_popup.dart';
import 'publicUser/homepage.dart';
import 'shelterAdmin/shelter_homepage.dart';
import 'slideTransition.dart';
import 'systemAdmin/admin_homepage.dart';

import '../controller/loginController.dart';
import '../controller/loginstate.dart';
import '../model/login_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final LoginController _controller = LoginController(LoginModel());
  final GoogleLoginController _gcontroller =
      GoogleLoginController(GoogleLoginModel());
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            color: Colors.white,
            height: 150.0,
            width: double.infinity,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Image.asset(
                    'assets/logo.png',
                    height: 100, // Adjust the height as needed
                  ),
                  const SizedBox(height:0), // Add 0 pixels of vertical space below the image
                ],
              ),
            ),
          ),
          const SizedBox(height: 50),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.lightBlueAccent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                // Added SingleChildScrollView
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),
                        const Text(
                          "LOG IN",
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 0),
                        const Divider(
                          color: Colors.black54,
                          indent: 50,
                          endIndent: 50,
                          thickness: 1,
                        ),
                        const SizedBox(height: 10),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Email",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Password",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        TextField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: _togglePasswordVisibility,
                            ),
                          ),
                        ),
                        const SizedBox(height: 0),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              // Handle "Forgot Password" action
                            },
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                  color: Color.fromRGBO(26, 35, 126, 1),
                                  fontFamily: 'Inter'
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo[900],
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 120, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                onPressed: () => _handleLogin(loginState),
                                child: const Text(
                                  "LOG IN",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontFamily: 'Inter'
                                  ),
                                ),
                              ),
                        const SizedBox(height: 16),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.black54,
                                indent: 10,
                                endIndent: 20,
                                thickness: 1,
                              ),
                            ),
                            Text("Don’t have an account?",
                                style: TextStyle(fontFamily: 'Inter'),),
                            Expanded(
                              child: Divider(
                                color: Colors.black54,
                                indent: 10,
                                endIndent: 20,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(createSlideTransition());
                          },
                          child: const Text(
                            'Sign Up or',
                            style: TextStyle(
                              color: Color.fromRGBO(26, 35, 126, 1),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _handleGoogleLogin(loginState),
                          icon:
                              Image.asset('assets/googleicon.png', height: 24),
                          label: const Text("Sign in with Google",style: TextStyle(fontFamily: 'Inter'),),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 80, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  void _handleLogin(LoginState loginState) async {
    setState(() {
      _isLoading = true;
    });
    _controller.setEmail(_emailController.text);
    _controller.setPassword(_passwordController.text);
    await dotenv.load(fileName: ".env");

    if(_emailController.text != dotenv.env['adminUsername'] &&
        _passwordController.text != dotenv.env['adminPassword']
    ){
      try {
        await _controller.loginSAdmin(loginState);
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const HomepageShelter()));
      } catch (e) {
        if (e.toString().contains('Invalid email or password. No matching user found.')) {
          try {
            await _controller.login(loginState);
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const Homepage()));
          } catch (e) {
            showErrorReportDialogWithText(context, "Username and password do not match");
          }
        } else {
          showErrorReportDialogWithText(context, e.toString());
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }else{
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomepageAdmin()));
    }
  }

  void _handleGoogleLogin(LoginState loginState) async {
    try {
      await _gcontroller.googleSignIn.signOut();
      await _gcontroller.handleSignIn(loginState);
      if(_gcontroller.gmodel.currentUser!.email.isNotEmpty){
        try {
          await _gcontroller.loginSAdmin(loginState);
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const HomepageShelter()));
        } catch (e) {
          if (e.toString().contains('No matching user found.')) {
            try {
              await _gcontroller.glogin(loginState);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sign in as ${_gcontroller.gmodel.currentUser!.email}')),
              );
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const Homepage()));
            } catch (e) {
              showErrorReportDialogWithText(context, "No matching user found");
              _gcontroller.handleSignOut(loginState);
            }
          } else {
            showErrorReportDialogWithText(context, e.toString());
            _gcontroller.handleSignOut(loginState);
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error signing in: $e')),
      );
    }
  }

  void _navigateToShelterSignUpPage() {
    // Direct navigation without custom transitions for testing
    //Navigator.of(context).push(MaterialPageRoute(builder: (context) => ShelterSignUpPage()));
  }
}
