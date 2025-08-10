import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/loginstate.dart';
import '../../controller/profile_controller.dart';
import '../bottomnavbar.dart';
import 'volunteer.dart';
import 'donationprofile.dart';
import 'profileinfo.dart';

class ProfilePage extends StatefulWidget {
  final int selectedIconIndex;

  const ProfilePage({super.key, required this.selectedIconIndex});

  @override
  ProfilePageState createState() => ProfilePageState();
}

class ProfilePageState extends State<ProfilePage> {
  late int _selectedIconIndex;
  final ProfileController profileController = ProfileController();

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              const Text(
                'User Profile',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        FutureBuilder<List<Map<String, dynamic>>>(
                          future:
                              profileController.getProfileFromAWS(loginState),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircleAvatar(
                                radius: 50,
                                child: CircularProgressIndicator(),
                              );
                            } else if (snapshot.hasError ||
                                !snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return Stack(
                                children: [
                                  const CircleAvatar(
                                    radius: 50,
                                    backgroundImage:
                                        AssetImage('assets/SafeSpot2.png'),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: CircleAvatar(
                                      radius: 15,
                                      backgroundColor:
                                          const Color.fromARGB(255, 12, 3, 108),
                                      child: IconButton(
                                        icon: const Icon(Icons.edit,
                                            size: 15, color: Colors.white),
                                        onPressed: () {
                                          // Handle profile picture change
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              final profileData = snapshot.data!.first;
                              final String name =
                                  "${profileData['fname']} ${profileData['lname']}" ??
                                      'Unknown Name';
                              final String email =
                                  profileData['email'] ?? 'No Email';
                              final Uint8List? profileImage =
                                  profileData['user_image'];

                              return Column(
                                children: [
                                  Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 50,
                                        backgroundImage: profileImage != null
                                            ? MemoryImage(profileImage)
                                            : const AssetImage(
                                                    'assets/SafeSpot2.png')
                                                as ImageProvider,
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: CircleAvatar(
                                          radius: 15,
                                          backgroundColor: const Color.fromARGB(
                                              255, 12, 3, 108),
                                          child: IconButton(
                                            icon: const Icon(Icons.edit,
                                                size: 15, color: Colors.white),
                                            onPressed: () {
                                              // Handle profile picture change
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    name,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(email),
                                ],
                              );
                            }
                          },
                        )
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              _buildProfileButton(
                  context, Icons.volunteer_activism, '   Volunteering', () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VolunteerPage(),
                    ));
              }),
              _buildProfileButton(context, Icons.card_giftcard, '   Donation',
                  () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DonationProfilePage(),
                    ));
              }),
              _buildProfileButton(
                  context, Icons.person, '   Personal Information', () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PersonalInfoPage(),
                    ));
              }),
              const SizedBox(height: 24),
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildNotificationTile('Notification 1'),
                    _buildNotificationTile('Notification 2'),
                    _buildNotificationTile('Notification 3'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Bottom Navigation Bar with Custom Widget
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index; // Update the selected icon
          });
        },
      ),
    );
  }

  Widget _buildProfileButton(BuildContext context, IconData icon, String title,
      VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24),
        label: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            const Icon(Icons.arrow_forward_ios_outlined, size: 24),
          ],
        ),
        style: ElevatedButton.styleFrom(
          foregroundColor: const Color.fromARGB(255, 255, 255, 255),
          backgroundColor: const Color.fromARGB(255, 12, 3, 108),
          minimumSize: const Size(double.infinity, 50),
          side: const BorderSide(color: Colors.grey),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }

  Widget _buildNotificationTile(String title) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(title),
      ),
    );
  }
}
