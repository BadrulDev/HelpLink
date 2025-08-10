import 'package:flutter/material.dart';

import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';
import 'admin_bottomnavbar.dart';
import 'admin_shelter_menu.dart';

class AdminShelter extends StatefulWidget {
  final int selectedIconIndex;

  const AdminShelter({
    super.key,
    required this.selectedIconIndex,
  });

  @override
  AdminShelterState createState() => AdminShelterState();
}

class AdminShelterState extends State<AdminShelter> {
  final ShelterpageController controller = ShelterpageController(ShelterpageModel());
  int _selectedIconIndex = 2; // Default to the shelter icon

  void _onIconSelected(int index) {
    setState(() {
      _selectedIconIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),
            const Text(
              'Managing Shelter',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Approve or Reject Shelters',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 0),
            const Text(
              'Approve shelters or remove duplicates and invalid applications.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40.0, // Set the desired height
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search for Shelters',
                        suffixIcon: Container(
                          color: const Color.fromARGB(0, 15, 75, 124),
                          child: Icon(Icons.search, color: Colors.blue[900]),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal:
                            15.0), // Adjust vertical and horizontal padding
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Sorted by Date followed by Latest',style: TextStyle(fontSize: 16)),
            FutureBuilder<List<Map<String, dynamic>>>(
            future: controller.getShelterRequest(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No request pending'));
              } else {
                final shelterRequest = snapshot.data!;
                return Expanded(
                  child: ListView.builder(
                    itemCount: shelterRequest.length, // Replace with the actual number of shelters
                    itemBuilder: (context, index) {
                      final shelter = shelterRequest[index];
                      return Column(
                        children: [
                          ListTile(
                            leading: shelter['shelter_image'] != null
                                ? Image.memory(
                              shelter['shelter_image'],
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            )
                                : const Icon(
                              Icons.night_shelter,
                              size: 40,
                            ),
                            title: Text(
                              shelter['shelter_name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.0, // Set the desired font size
                              ),
                            ),
                            subtitle: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Address: ${shelter['address']}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.blue[900]), // Set the desired style
                                  ),
                                ],
                              ),
                            ),
                            trailing: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AdminShelterMenu(
                                          selectedIconIndex:
                                          _selectedIconIndex,
                                          shelterId: shelter['shelterid'],
                                          shelterName: shelter['shelter_name'],
                                          fullAddress: shelter['address'],
                                          buildingNo: shelter['buildingNo'],
                                          availableCapacity: shelter['shelter_capacity'],
                                          city: shelter['city'],
                                          state: shelter['state'],
                                          latitude: shelter['latitude'],
                                          longitude: shelter['longitude'],
                                        ),
                                  ),
                                ).then((result) {
                                    Future.delayed(const Duration(milliseconds: 500), () {
                                      setState(() {
                                      });
                                    });
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                // Remove padding
                                minimumSize: const Size(20, 20),
                                // Set the desired size
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('View Details',
                                  style:
                                  TextStyle(fontSize: 12, color: Colors.black)),
                            ),
                          ),
                          const Divider(),
                          // Add a divider between each ListTile
                        ],
                      );
                    },
                  ),
                );
              }
            }
            )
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
