import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/personalinfo_controller.dart';
import '../../model/login_model.dart';
import '../../controller/loginController.dart';
import '../../controller/loginstate.dart';
import '../../controller/profile_controller.dart';
import '../../model/personalinfo_model.dart';
import 'homepage.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  PersonalInfoPageState createState() => PersonalInfoPageState();
}

class PersonalInfoPageState extends State<PersonalInfoPage> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    final ProfileController profileController = ProfileController();
    final LoginController loginController = LoginController(LoginModel());
    final GoogleLoginController gloginController = GoogleLoginController(GoogleLoginModel());
    final PersonalinfoController personalinfoController =
        PersonalinfoController(PersonalinfoModel());
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('User Profile',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<List<Map<String, dynamic>>>(
              future: profileController.getProfileFromAWS(loginState),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        child: CircularProgressIndicator(),
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('...',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('...',
                              style:
                                  TextStyle(fontSize: 16, color: Colors.grey)),
                        ],
                      ),
                    ],
                  );
                } else if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Row(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage('assets/SafeSpot2.png'),
                      ),
                    ],
                  );
                } else {
                  final profileData = snapshot.data!.first;
                  final String name =
                      "${profileData['fname']} ${profileData['lname']}";
                  final String email = profileData['email'] ?? 'No Email';
                  final Uint8List? profileImage = profileData['user_image'];
                  return SizedBox(
                    width: MediaQuery.of(context).size.width, // Use the full screen width
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: profileImage != null
                              ? MemoryImage(profileImage)
                              : const AssetImage('assets/logo.png') as ImageProvider,
                        ),
                        const SizedBox(width: 16), // Spacing between avatar and text
                        Expanded( // Ensures the text column adapts to the available space
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis, // Handles long text
                              ),
                              Text(
                                email,
                                style: const TextStyle(fontSize: 16, color: Colors.grey),
                                overflow: TextOverflow.ellipsis, // Handles long text
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );

                }
              },
            ),
            const SizedBox(height: 20),
            const Text('Personal Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('Below is your personal information',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 20),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: personalinfoController.getPersonalInfoFromAWS(loginState),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading..."));
                } else if (snapshot.hasError) {
                  return const Center(child: Text("Failed to get data"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Loading..."));
                } else {
                  final personalInfoList = snapshot.data!;
                  final personalInfo = personalInfoList.first;
                  final String farahanim =
                      personalInfo['farahanim'] ?? 'First Name';
                  final String lname = personalInfo['lname'] ?? 'Last Name';
                  final String gender = personalInfo['gender'] ?? 'Gender';
                  final String email = personalInfo['email'] ?? 'Email';
                  final String phone = personalInfo['phone'] ?? 'First Name';
                  final String password =
                      personalInfo['password'] ?? 'First Name';
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('First Name',
                                    style: TextStyle(fontSize: 16)),
                                const SizedBox(height: 8),
                                TextField(
                                  decoration: InputDecoration(
                                    border: const OutlineInputBorder(),
                                    hintText: farahanim,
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
                                const Text('Last Name',
                                    style: TextStyle(fontSize: 16)),
                                const SizedBox(height: 8),
                                TextField(
                                  decoration: InputDecoration(
                                    border: const OutlineInputBorder(),
                                    hintText: lname,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Gender', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        hint: const Text('Select Gender'),
                        items: ['Male', 'Female'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {},
                      ),
                      const SizedBox(height: 20),
                      const Text('Email', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.email),
                          hintText: email,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Phone Number',
                          style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.phone),
                          hintText: '+60$phone',
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Password', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      TextField(
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                          hintText: password,
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: 230,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () {
                    try {
                      loginController.logout(loginState);
                      gloginController.handleSignOut(loginState);
                    } catch (e) {
                      print('failed to logout');
                    } finally {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const Homepage()),
                      );
                    }
                  },
                  child: const Text('Logout'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: 230,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.indigo[900],
                  ),
                  onPressed: () {
                    try {
                      // loginController.logout(loginState);
                      // gloginController.handleSignOut(loginState);
                    } catch (e) {
                      print('failed to logout');
                    } finally {
                      // Navigator.pushReplacement(
                      //   context,
                      //   MaterialPageRoute(
                      //       builder: (context) => const Homepage()),
                      // );
                    }
                  },
                  child: const Center(child: Text('Change to shelter account',)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
