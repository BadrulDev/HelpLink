import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shelter_donationdetailsview.dart';
import '../../controller/donationscreen_controller.dart';
import '../../controller/loginstate.dart';
import '../../model/donationscreen_model.dart';
import '../shelter_bottomnavbar.dart';

class ManageDonationsScreen extends StatefulWidget {
  final int selectedIconIndex;

  const ManageDonationsScreen({super.key, required this.selectedIconIndex});

  @override
  ManageDonationsScreenState createState() => ManageDonationsScreenState();
}

class ManageDonationsScreenState extends State<ManageDonationsScreen> {
  late int _selectedIconIndex;
  final DonationscreenController donationscreenController =
      DonationscreenController(DonationScreenModel());
  late Future<List<Map<String, dynamic>>> donationList;

  String selectedFilter = "All";
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  Future<List<Map<String, dynamic>>> getDonationListFromAWS() async {
    return donationscreenController.getDonationListFromAWS();
  }

  Future<void> reloadPage() async {
    setState(() {
      donationList = getDonationListFromAWS();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    donationscreenController.setShelterId(loginState.loggedUserid);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Donations',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search and Filter Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for items',
                      hintStyle: const TextStyle(fontFamily: 'Inter'),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF000080),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.search, color: Colors.white),
                          ),
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              "Donations Information",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: donationscreenController.getTotalDonationDonatorFromAWS(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Row(
                    children: [
                      _buildInfoCardWithIcon(
                        icon: Icons.attach_money,
                        color: Colors.blue,
                        title: "Total Donations",
                        value: "Loading...",
                      ),
                      const SizedBox(width: 10),
                      _buildInfoCardWithIcon(
                        icon: Icons.people,
                        color: Colors.blue,
                        title: "Total Donators",
                        value: "Loading...",
                      ),
                    ],
                  );
                } else if (snapshot.hasError || !snapshot.hasData) {
                  return const Row(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage('assets/logo.png'),
                      ),
                    ],
                  );
                } else if (snapshot.data!.isEmpty) {
                  return Row(
                    children: [
                      _buildInfoCardWithIcon(
                        icon: Icons.attach_money,
                        color: Colors.blue,
                        title: "Total Donations",
                        value: "RM 0.00",
                      ),
                      const SizedBox(width: 10),
                      _buildInfoCardWithIcon(
                        icon: Icons.people,
                        color: Colors.blue,
                        title: "Total Donators",
                        value: "0 Donators",
                      ),
                    ],
                  );
                } else {
                  final totalDonationDonator = snapshot.data!.first;
                  final String totalDonationString =
                      totalDonationDonator['totalDonation'] ?? '0';
                  final double totalDonationDouble =
                      double.tryParse(totalDonationString) ?? 0.00;
                  final String formattedTotalDonation =
                      totalDonationDouble.toStringAsFixed(2);
                  final double totalDonatorDouble =
                      totalDonationDonator['totalDonator'] ?? 0;
                  final String totalDonatorString =
                      totalDonatorDouble.toStringAsFixed(0);
                  return Row(
                    children: [
                      _buildInfoCardWithIcon(
                        icon: Icons.attach_money,
                        color: Colors.blue,
                        title: "Total Donations",
                        value: "RM $formattedTotalDonation",
                      ),
                      const SizedBox(width: 10),
                      _buildInfoCardWithIcon(
                        icon: Icons.people,
                        color: Colors.blue,
                        title: "Total Donators",
                        value: "$totalDonatorString Donators",
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Text(
                  'Filter:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(width: 5),
                DropdownButton<String>(
                  value: selectedFilter,
                  underline: Container(),
                  items: ["All", "Not Purchased", "Purchased"].map((filter) {
                    return DropdownMenuItem<String>(
                      value: filter,
                      child: Text(filter),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedFilter = value!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              "List Of Donations",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter'),
            ),
            //--------------------------------------future builder for list if donations
            FutureBuilder(
                future: getDonationListFromAWS(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No donations found.'));
                  } else {
                    List<Map<String, dynamic>> donationList = snapshot.data!;
                    List<Map<String, dynamic>> filteredDonations =
                        donationList.where((donationList) {
                      final matchesFilter = selectedFilter == "All" ||
                          donationList["status"] == selectedFilter;
                      final matchesSearchQuery = searchQuery.isEmpty ||
                          (donationList["DonatedItem"]
                                  ?.toString()
                                  .toLowerCase()
                                  .contains(searchQuery.toLowerCase()) ??
                              false);
                      return matchesFilter && matchesSearchQuery;
                    }).toList();
                    return Expanded(
                      child: StatefulBuilder(
                        builder: (BuildContext context, StateSetter setState) {
                          return ListView.builder(
                            itemCount: filteredDonations.length,
                            itemBuilder: (context, index) {
                              final donation = filteredDonations[index];
                              return Card(
                                color: Colors.white,
                                // Set background color to white
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  title: Text("${donation['DonatedItem']}"),
                                  subtitle: Text(
                                    "Status: ${donation["status"]}",
                                    style: TextStyle(
                                      color: donation["status"] == "Purchased"
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: ElevatedButton(
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              DonationDetailsScreen(
                                                  donationId:
                                                      donation["donationId"]),
                                        ),
                                      ).then((result) {
                                        if (result == true) {
                                          setState(() {
                                            reloadPage();
                                          });
                                        }
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Color.fromRGBO(26, 35, 126, 1.0),
                                      side: const BorderSide(
                                          color: Color.fromRGBO(26, 35, 126, 1.0)),
                                    ),
                                    child: const Text(
                                      'View Details',
                                      style: TextStyle(fontFamily: 'Inter'),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  }
                })
          ],
        ),
      ),
      bottomNavigationBar: ShelterCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildInfoCardWithIcon({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        height: 120, // Fixed height for all cards
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon with background
                CircleAvatar(
                  radius: 20,
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(
                    icon,
                    size: 20,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12), // Space between icon and text
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow:
                        TextOverflow.ellipsis, // Ensure text doesn't overflow
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15), // Space between title and value
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
