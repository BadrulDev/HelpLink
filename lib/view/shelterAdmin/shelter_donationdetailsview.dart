import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/donationscreen_controller.dart';
import '../../controller/loginstate.dart';
import '../../model/donationscreen_model.dart';

class DonationDetailsScreen extends StatefulWidget {
  final String donationId;

  const DonationDetailsScreen({
    super.key,
    required this.donationId,
  });

  @override
  DonationDetailsScreenState createState() => DonationDetailsScreenState();
}

class DonationDetailsScreenState extends State<DonationDetailsScreen> {
  late Future<List<Map<String, dynamic>>> totalList;
  final DonationscreenController donationscreenController =
      DonationscreenController(DonationScreenModel());

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    donationscreenController.setShelterId(loginState.loggedUserid);
    donationscreenController.setDonationId(widget.donationId);
    totalList = donationscreenController.getDonationDetailsFromAWS();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder(
          future: totalList,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No donations found.'));
            } else {
              final donationDetails = snapshot.data!.first;
              final String donatedMoneyString =
                  donationDetails['donatedMoney'] ?? '0';
              final double donatedMoneyDouble =
                  double.tryParse(donatedMoneyString) ?? 0.00;
              final String decimalDonatedMoney =
                  donatedMoneyDouble.toStringAsFixed(2);
              final String donationStatus =
                  donationDetails['status'] ?? 'Not Purchased';
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: donationDetails['user_image'] != null
                              ? MemoryImage(donationDetails['user_image'])
                              : null,
                          child: donationDetails['user_image'] == null
                              ? const Icon(Icons.person,
                                  size: 30, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          donationDetails['fullName'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Donator Information",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildInfoRow(
                        Icons.phone, "Phone", "+60${donationDetails['phone']}"),
                    buildUnderline(),
                    const SizedBox(height: 20),
                    buildInfoRow(
                        Icons.email, "Email", "${donationDetails['email']}"),
                    buildUnderline(),
                    const SizedBox(height: 20),

                    // Donation Information
                    const Text(
                      "Donation Information",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 10),
                    buildInfoRowWithoutIcon(
                        "Items Donated", "${donationDetails['donatedItem']}"),
                    buildUnderline(),
                    const SizedBox(height: 20),

                    buildInfoRowWithoutIcon(
                        "Total Price", "RM$decimalDonatedMoney"),
                    buildUnderline(),
                    const SizedBox(height: 20),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Donation Status",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Current Status: ",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              donationStatus,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: donationStatus == 'Purchased'
                                    ? Colors.green // green for Purchased
                                    : Colors.red, // red for Not Purchased
                              ),
                            )
                          ],
                        ),
                        buildUnderline(),
                        const SizedBox(height: 8),
                        if (donationStatus != 'Purchased')
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return Dialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Align(
                                              alignment: Alignment.topRight,
                                              child: IconButton(
                                                icon: const Icon(Icons.close),
                                                onPressed: () {
                                                  Navigator.pop(
                                                      context); // Close popup
                                                },
                                              ),
                                            ),
                                            CircleAvatar(
                                              radius: 40,
                                              backgroundColor:
                                                  Colors.blue.shade900,
                                              child: const Icon(
                                                Icons.help_outline,
                                                size: 50,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Center(
                                              child: Text(
                                                "Donation Status Confirmation",
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: 'Inter',
                                                  color: Colors.blue.shade900,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            const Text(
                                              'Are you sure you want to change the donation status from Not Purchased to Purchased?',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Inter',
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(width: 5),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                ElevatedButton(
                                                  onPressed: () {
                                                    try {
                                                      donationscreenController
                                                          .updateDonationDetails();
                                                      Navigator.pop(context);
                                                    } catch (e) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                              const SnackBar(
                                                                  content: Text(
                                                                      'Fail to Update Status')));
                                                    } finally {
                                                      Navigator.pop(
                                                          context, true);
                                                    }
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.green,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    minimumSize: const Size(100,
                                                        40), // Set minimum size for the button
                                                  ),
                                                  child: const Text(
                                                    "Yes",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.white,
                                                      fontFamily: 'Inter',
                                                    ),
                                                  ),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.pop(
                                                        context); // Close popup
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF0B036C),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    minimumSize: const Size(100,
                                                        40), // Set minimum size for the button
                                                  ),
                                                  child: const Text(
                                                    "Cancel",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.white,
                                                      fontFamily: 'Inter',
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                foregroundColor: Colors.white,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text("Purchased"),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }
          }),
      //-----------------------------end of future builder using body directly
    );
  }

  Widget buildInfoRow(IconData icon, String label, String data) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            "$label:",
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                data,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInfoRowWithoutIcon(String label, String data) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "$label:",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
          ),
          Flexible(
            child: Text(
              data,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildUnderline() {
    return const Divider(
      color: Colors.grey,
      thickness: 1,
      height: 16,
    );
  }
}
