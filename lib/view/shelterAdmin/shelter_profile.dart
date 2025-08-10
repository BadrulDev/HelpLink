import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';

import '../../controller/loginController.dart';
import '../../controller/loginstate.dart';
import '../../controller/shelterpage_controller.dart';
import '../../model/login_model.dart';
import '../../model/shelterpage_model.dart';
import '../publicUser/homepage.dart';
import '../shelter_bottomnavbar.dart';

class UserProfileShelter extends StatefulWidget {
  final int selectedIconIndex;

  const UserProfileShelter({super.key, required this.selectedIconIndex});

  @override
  UserProfileShelterState createState() => UserProfileShelterState();
}

class UserProfileShelterState extends State<UserProfileShelter> {
  late int _selectedIconIndex;
  bool isOpen = true; // State for shelter status
  String currentCapacity = '167'; // Example current capacity
  String totalCapacity = '250'; // Example total capacity

  late Future<List<Map<String, dynamic>>> shelterDetail;
  final ShelterpageController controller =
      ShelterpageController(ShelterpageModel());
  final LoginController loginController = LoginController(LoginModel());
  final GoogleLoginController gloginController = GoogleLoginController(GoogleLoginModel());

  @override
  void initState() {
    super.initState();

    _selectedIconIndex = widget.selectedIconIndex;
    _loadCapacityValues();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    shelterDetail =
        controller.getShelterDetailFromAWS(loginState.loggedShelterid);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<List<Map<String, dynamic>>>(
              future: shelterDetail,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Text(
                    'Loading...',
                    style: TextStyle(fontSize: 14),
                  );
                } else if (snapshot.hasError) {
                  return Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(fontSize: 14, color: Colors.red),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No items', style: TextStyle(fontSize: 14));
                } else {
                  final shelters = snapshot.data?.first;
                  final Uint8List? shelterImage = shelters?['user_image'];
                  return Row(
                    children: [
                      CircleAvatar(
                          radius: 40,
                          backgroundImage: shelterImage != null
                              ? MemoryImage(shelterImage)
                              : null),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shelters?['shelter_name'] ?? 'No Shelter Name',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(shelters?['email'] ?? 'No email',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Shelter Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Inter',
                  ),
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: shelterDetail,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        'Loading...',
                        style: TextStyle(fontSize: 14),
                      );
                    } else if (snapshot.hasError) {
                      return Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Text('No items',
                          style: TextStyle(fontSize: 14));
                    } else {
                      final shelters = snapshot.data?.first;
                      isOpen = shelters?['ison'];
                      return Row(
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              !isOpen == true
                                  ? controller.updateShelterStatus(loginState.loggedShelterid,1)
                                  : print('act dono');
                              Future.delayed(const Duration(milliseconds: 500), () {
                                setState(() {
                                });
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor:
                                  isOpen ? Colors.green : Colors.white,
                              side: BorderSide(
                                color: isOpen ? Colors.green : Colors.grey,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Open',
                              style: TextStyle(
                                color: isOpen ? Colors.white : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          OutlinedButton(
                            onPressed: () {
                              !isOpen == false
                                  ? controller.updateShelterStatus(loginState.loggedShelterid,0)
                                  : print('act dono');
                              Future.delayed(const Duration(milliseconds: 500), () {
                                setState(() {
                                });
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor:
                                  !isOpen ? Colors.red : Colors.white,
                              side: BorderSide(
                                color: !isOpen ? Colors.red : Colors.grey,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Closed',
                              style: TextStyle(
                                color: !isOpen ? Colors.white : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCapacityCard('Current Capacity', currentCapacity),
                const SizedBox(width: 10),
                _buildCapacityCard('Total Capacity', totalCapacity),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _editCapacity,
              style: ElevatedButton.styleFrom(
                side: const BorderSide(color: Colors.black),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Edit Capacity',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.normal,
                  fontFamily: 'Inter',
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Personal Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                )),
            // const SizedBox(height: 10),
            Text(
              'Below is your personal information.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 10),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: shelterDetail,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Text(
                    'Loading...',
                    style: TextStyle(fontSize: 14),
                  );
                } else if (snapshot.hasError) {
                  return Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(fontSize: 14, color: Colors.red),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No items', style: TextStyle(fontSize: 14));
                } else {
                  final shelters = snapshot.data?.first;
                  final Uint8List? shelterImage = shelters?['user_image'];
                  return Column(
                    children: [
                      _buildInfoField('Shelter Name',
                          shelters?['shelter_name'] ?? 'No Shelter Name'),
                      _buildInfoField('Shelter Address',
                          shelters?['address'] ?? 'No Address'),
                      _buildInfoField('Email', shelters?['email'] ?? 'No Email',
                          isEditable: false),
                      _buildInfoField(
                          'Phone Number', shelters?['phone'] ?? 'No Phone',
                          isEditable: false),
                      _buildPasswordField(
                          'Password', shelters?['password'] ?? 'No Password'),
                    ],
                  );
                }
              },
            ),

            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                // onPressed: () {
                // Use Navigator to navigate to the Homepage
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (context) => Homepage()),
                // );
                // },
                onPressed: () {
                  try {
                    loginController.logout(loginState);
                    gloginController.handleSignOut(loginState);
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
                  minimumSize: const Size(double.infinity,
                      50), // Make button longer (width: full, height: 50)
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: Text('Log out',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Inter',
                    )),
              ),
            ),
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

  Future<void> _loadCapacityValues() async {
    // final prefs = await SharedPreferences.getInstance();
    // setState(() {
    //   currentCapacity = prefs.getString('currentCapacity') ?? '167';
    //   totalCapacity = prefs.getString('totalCapacity') ?? '250';
    // });
    setState(() {
      currentCapacity = '167';
      totalCapacity = '250';
    });
  }

  // Future<void> _saveCapacityValues(String current, String total) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString('currentCapacity', current);
  //   await prefs.setString('totalCapacity', total);
  // }

  Future<void> _editCapacity() async {
    // final updatedCapacity = await showCapacityDialog(
    //   context,
    //   currentCapacity,
    //   totalCapacity,
    // );
    //
    // if (updatedCapacity != null) {
    //   setState(() {
    //     currentCapacity = updatedCapacity['currentCapacity'] ?? currentCapacity;
    //     totalCapacity = updatedCapacity['totalCapacity'] ?? totalCapacity;
    //   });
    //   await _saveCapacityValues(currentCapacity, totalCapacity);
    // }
  }

  Future<Map<String, String>?> showCapacityDialog(
      BuildContext context, String currentCapacity, String totalCapacity) {
    final TextEditingController currentController =
        TextEditingController(text: currentCapacity);
    final TextEditingController totalController =
        TextEditingController(text: totalCapacity);

    return showDialog<Map<String, String>>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Capacity',
                style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manage the capacity of your shelter by updating the current and total values.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 10), // Add spacing below the description
              const Text(
                'Current Capacity',
                style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4.0),
              TextField(
                controller: currentController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              const Text(
                'Total Capacity',
                style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4.0),
              TextField(
                controller: totalController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop({
                  'currentCapacity': currentController.text,
                  'totalCapacity': totalController.text,
                });
              },
              child: const Text(
                'Save Changes',
                style:
                    TextStyle(color: Colors.white), // Set text color to white
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    Color(0xFF0B036C), // Set background color using hex code
                minimumSize: Size(double.infinity, 50), // Set button size),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoField(String label, String value, {bool isEditable = true}) {
    Icon? icon;

    // Assign appropriate icons for each label
    switch (label) {
      case 'Shelter Name':
        icon = Icon(Icons.home, color: Colors.blue);
        break;
      case 'Shelter Address':
        icon = Icon(Icons.location_on, color: Colors.blue);
        break;
      case 'Email':
        icon = Icon(Icons.email, color: Colors.blue);
        break;
      case 'Phone Number':
        icon = Icon(Icons.phone, color: Colors.blue);
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              )),
          const SizedBox(height: 5),
          TextField(
            controller: TextEditingController(text: value),
            readOnly: !isEditable,
            decoration: InputDecoration(
              prefixIcon: icon,
              border: OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              )),
          const SizedBox(height: 5),
          TextField(
            obscureText: true,
            controller: TextEditingController(text: value),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.lock, color: Colors.blue),
              suffixIcon: Icon(Icons.edit),
              border: OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 5),
            Text(value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                )),
          ],
        ),
      ),
    );
  }
}
