import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shelter_volunteerdetailsview.dart';
import '../../controller/loginstate.dart';
import '../../controller/mngvolunteermain_controller.dart';
import '../../model/mngvolunteermain_model.dart';
import '../shelter_bottomnavbar.dart';

class VolunteerManagementScreen extends StatefulWidget {
  final int selectedIconIndex;

  const VolunteerManagementScreen({super.key, required this.selectedIconIndex});

  @override
  State<VolunteerManagementScreen> createState() =>
      _VolunteerManagementScreenState();
}

class _VolunteerManagementScreenState extends State<VolunteerManagementScreen> {
  late int _selectedIconIndex;
  late String statusUpdate;

  String searchQuery = '';
  String selectedStatus = 'All';
  final MngVolunteerMainController mngVolunteerController =
      MngVolunteerMainController(MngVolunteerMainModel());

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    mngVolunteerController.setShelterId(loginState.loggedShelterid);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Volunteer Management',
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
            Row(
              children: [
                // Search bar
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for volunteers',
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
                  value: selectedStatus,
                  onChanged: (newValue) {
                    setState(() {
                      selectedStatus = newValue!;
                    });
                  },
                  items: ['All', 'Pending', 'Approved', 'Rejected']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(
                              status,
                              style: const TextStyle(fontFamily: 'Inter'),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'List of Volunteers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: mngVolunteerController.getVolunteerFromAWS(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading..."));
                } else if (snapshot.hasError) {
                  // return const Center(child: Text("Failed to get data"));
                  return Center(child: Text(snapshot.error.toString()));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No data available"));
                } else {
                  List<Map<String, dynamic>> volunteers = snapshot.data!;
                  List<Map<String, dynamic>> filteredVolunteers =
                      volunteers.where((volunteer) {
                    bool matchesSearch = volunteer['name']
                        .toLowerCase()
                        .contains(searchQuery.toLowerCase());
                    bool matchesStatus = selectedStatus == 'All' ||
                        volunteer['status'] == selectedStatus;
                    return matchesSearch && matchesStatus;
                  }).toList();

                  return Expanded(
                    child: ListView.builder(
                      itemCount: filteredVolunteers.length,
                      itemBuilder: (context, index) {
                        final volunteer = filteredVolunteers[index];
                        return Card(
                          color: Colors.white, // Set background color to white
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor:
                                  getColorFromString(volunteer['color']),
                              backgroundImage: volunteer['user_image'] != null
                                  ? MemoryImage(volunteer['user_image'])
                                  : null,
                              child: volunteer['user_image'] == null
                                  ? const Icon(Icons.person,
                                      color: Colors.white)
                                  : null,
                            ),
                            title: Text(
                              volunteer['name'],
                              style: const TextStyle(fontFamily: 'Inter'),
                            ),
                            subtitle: Text(
                              'Status: ${volunteer['status']}',
                              style: TextStyle(
                                color: getColorFromString(volunteer['color']),
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Inter',
                              ),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () async {
                                final updatedStatus = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VolunteerDetailsScreen(
                                        name: volunteer['name'] ?? 'Unknown',
                                        phone: "+60${volunteer['phone']}",
                                        email: "${volunteer['email']}",
                                        task:
                                            volunteer['task'] ?? 'Not Assigned',
                                        date: volunteer['volunteer_date'] ??
                                            'N/A',
                                        time: volunteer['volunteer_time'] ??
                                            'N/A',
                                        status:
                                            volunteer['status'] ?? 'Unknown',
                                        statusColor: getColorFromString(
                                            volunteer['color']),
                                        selectedIconIndex: _selectedIconIndex,
                                        volunteerId: volunteer['volunteerId'] ??
                                            'Unknown',
                                        userImage: volunteer['user_image'],
                                      ),
                                    ));
                                if (updatedStatus != null) {
                                  await Future.delayed(
                                      const Duration(seconds: 1));
                                  setState(() {
                                    volunteer['status'] = updatedStatus;
                                  });
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor:
                                    getColorFromString(volunteer['color']),
                                side: BorderSide(
                                    color:
                                        getColorFromString(volunteer['color'])),
                              ),
                              child: const Text(
                                'View Details',
                                style: TextStyle(fontFamily: 'Inter'),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
              },
            )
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

  Color getColorFromString(String colorString) {
    switch (colorString) {
      case 'Colors.green':
        return Colors.green;
      case 'Colors.red':
        return Colors.red;
      case 'Colors.orange':
        return Colors.orange;
      // Add more colors as needed
      default:
        return Colors.grey; // Default color if not found
    }
  }
}
