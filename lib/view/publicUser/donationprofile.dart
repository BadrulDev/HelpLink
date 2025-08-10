import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controller/donation_controller.dart';
import '../../controller/loginstate.dart';
import '../../controller/profile_controller.dart';
import '../../controller/shelterpage_controller.dart';
import '../../model/donation_model.dart';
import '../../model/shelterpage_model.dart';
import 'donate.dart';

class DonationProfilePage extends StatefulWidget {
  const DonationProfilePage({super.key});

  @override
  DonationProfilePageState createState() => DonationProfilePageState();
}

class DonationProfilePageState extends State<DonationProfilePage> {
  final ProfileController profileController = ProfileController();
  final DonationController donationController =
      DonationController(DonationModel());
  final ShelterpageController controller =
      ShelterpageController(ShelterpageModel());

  @override
  void initState() {
    super.initState();
    donationController.getDonationMoreFromAWS();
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
        title:
            const Text('User Profile', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Inter')),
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
            const Text('Donations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Inter')),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: donationController.getUserDonationFromAWS(loginState),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading...",style: TextStyle(fontFamily: 'Inter')));
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No Donation Ever Recorded',
                          style: TextStyle(fontSize: 13, color: Colors.grey,fontFamily: 'Inter')),
                      SizedBox(height: 10),
                    ],
                  );
                } else {
                  final donation = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You have ${donation.length} Donation record',
                          style: const TextStyle(
                              fontSize: 13, color: Colors.grey,fontFamily: 'Inter')),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 260,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: donation.length,
                            itemBuilder: (context, index) {
                              final item = donation[index];
                              final String location =
                                  item['shelter_name'] ?? 'No Location';
                              final String total =
                                  item['Total_Donation'] ?? '-';
                              final String date = item["Date"] != null
                                  ? item["Date"].toString()
                                  : "No Date";

                              return Container(
                                height: 800,
                                width: 200,
                                margin: const EdgeInsets.only(right: 10),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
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
                                                'assets/logo.png',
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
                                            Text(location,
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold,fontFamily: 'Inter')),
                                            Text(date,
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Color.fromRGBO(
                                                        26, 35, 126, 1))),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8.0,
                                          left: 8.0,
                                        ),
                                        child: Text(
                                            'RM ${double.parse(total).toStringAsFixed(2)}',
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Inter'
                                            )
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            const Text('Donate More',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            //------------------donate more
            FutureBuilder<List<Map<String, dynamic>>>(
              future: donationController.getDonationMoreFromAWS(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading..."));
                } else if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'No Shelter in Need',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                } else {
                  final donationMore = snapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: donationMore.length,
                    // Use the actual data length
                    itemBuilder: (context, index) {
                      final donation = donationMore[index];
                      final String shelterid = donation['shelterid'] ?? '';
                      final String shelter_name =
                          donation['shelter_name'] ?? 'No Name';
                      final Uint8List? shelter_image =
                          donation['shelter_image'];
                      final String distance = donation['distance'] ?? '0';
                      final String all_item = donation['all_item'] ?? 'No item';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(10),
                                  right: Radius.circular(10),
                                ),
                                child: shelter_image != null &&
                                        shelter_image.isNotEmpty
                                    ? Image(
                                        image: MemoryImage(shelter_image),
                                        height: 100,
                                        width: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        'assets/logo.png', // Default asset image
                                        height: 100,
                                        width: 100,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        shelter_name ?? 'Unknown Shelter',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                            fontFamily: 'Inter'
                                        ),
                                      ),
                                      Text(
                                        '${double.parse(distance).toStringAsFixed(2)} KM away',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.green,
                                        ),
                                      ),
                                      const Row(
                                        children: [
                                          Icon(
                                            Icons.favorite_border_outlined,
                                            size: 16,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'needs:',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        all_item,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: SizedBox(
                                          width: 150,
                                          height: 30,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.transparent,
                                              shadowColor: Colors.transparent,
                                              side: BorderSide.none,
                                            ),
                                            onPressed: () async {
                                              final itemdata = await controller
                                                  .getShelterDonationFlaggedItemFromAWS(
                                                      donation['shelterid']);
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      DonatePage(
                                                    shelterName: donation[
                                                        'shelter_name'],
                                                    distance:
                                                        '${double.parse(donation['distance']).toStringAsFixed(2)}KM away',
                                                    list: itemdata,
                                                    shelterid:
                                                        donation['shelterid'],
                                                  ),
                                                ),
                                              );
                                            },
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons
                                                      .keyboard_double_arrow_right_sharp,
                                                  color: Color.fromARGB(
                                                      255, 21, 72, 167),
                                                  size: 18,
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Donate now',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: 'Inter',
                                                    color: Color.fromARGB(
                                                        255, 21, 72, 167),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
