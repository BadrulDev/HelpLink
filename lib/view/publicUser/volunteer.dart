import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';

import '../../controller/loginstate.dart';
import '../../controller/profile_controller.dart';
import '../../controller/volunteer_controller.dart';
import '../../model/volunteer_model.dart';

class VolunteerPage extends StatefulWidget {
  const VolunteerPage({super.key});

  @override
  VolunteerPageState createState() => VolunteerPageState();
}

class VolunteerPageState extends State<VolunteerPage> {
  final VolunteerController volunteerController =
      VolunteerController(VolunteerModel());
  final ProfileController profileController = ProfileController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);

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
                        backgroundImage: AssetImage('assets/logo.png'),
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
            const Text('Volunteering',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: volunteerController.getUserVolunteering(loginState),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading..."));
                } else if (snapshot.hasError) {
                  return const Center(child: Text("Failed to get data"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You have volunteered in 0 events',
                          style: TextStyle(fontSize: 16, color: Colors.grey)),
                      SizedBox(height: 20),
                      Text('Active Volunteering',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      Center(
                        child: Text('No Active Volunteering',
                            style: TextStyle(fontSize: 16, color: Colors.grey)),
                      )
                    ],
                  );
                } else {
                  final volunteer = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You have volunteered in ${volunteer.length} events',
                          style: TextStyle(fontSize: 16, color: Colors.grey)),
                      const SizedBox(height: 20),
                      const Text('Active Volunteering',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 250,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: volunteer.length,
                          itemBuilder: (context, index) {
                            final item = volunteer[index];
                            final String location =
                                item['shelter_name'] ?? 'No Location';
                            final String task =
                                item['TaskAssigned'] ?? 'No task';
                            final String date = item['volunteer_date'] ?? 'No Date';

                            return Container(
                              width: 250,
                              margin: const EdgeInsets.only(right: 10),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(10)),
                                      child: item['shelter_image'] != null &&
                                              item['shelter_image'].isNotEmpty
                                          ? Image(
                                              image: MemoryImage(
                                                  item['shelter_image']),
                                              height: 140,
                                              width: 250,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              'assets/SafeSpot2.png',
                                              // Default asset image
                                              height: 140,
                                              width: 250,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Volunteering Now',
                                            // Title from data
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.location_on,
                                                size: 16,
                                                color: Color.fromARGB(
                                                    255, 12, 3, 108),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                location,
                                                // Location from data
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Color.fromARGB(
                                                      255, 12, 3, 108),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            task, // Description from data
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Color.fromARGB(
                                                  255, 12, 3, 108),
                                            ),
                                          ),
                                          Text(
                                            date, // Date from data
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            const Text('Past Volunteering',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: volunteerController.getUserPastVolunteering(loginState),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading..."));
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No Past Volunteering',
                        style: TextStyle(fontSize: 16, color: Colors.grey)),
                  );
                } else {
                  final volunteer = snapshot.data!;
                  return SizedBox(
                    height: 250,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: volunteer.length,
                      itemBuilder: (context, index) {
                        final item = volunteer[index];
                        final String location =
                            item['shelter_name'] ?? 'No Location';
                        final String task = item['TaskAssigned'] ?? 'No task';
                        final String date = item['volunteer_date'] ?? 'No Date';

                        return Container(
                          width: 250,
                          margin: const EdgeInsets.only(right: 10),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(10)),
                                  child: item['shelter_image'] != null &&
                                          item['shelter_image'].isNotEmpty
                                      ? Image(
                                          image: MemoryImage(
                                              item['shelter_image']),
                                          // Use MemoryImage for Uint8List
                                          height: 140,
                                          width: 250,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          'assets/SafeSpot2.png',
                                          // Default asset image
                                          height: 140,
                                          width: 250,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Volunteered', // Title from data
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 16,
                                            color:
                                                Color.fromARGB(255, 12, 3, 108),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            location, // Location from data
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Color.fromARGB(
                                                  255, 12, 3, 108),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        task, // Description from data
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color:
                                              Color.fromARGB(255, 12, 3, 108),
                                        ),
                                      ),
                                      Text(
                                        date, // Date from data
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
