import 'package:flutter/material.dart';

import 'shelter_stockmain.dart';
import 'shelter_mngdonationmain.dart';
import 'shelter_mngvolunteermain.dart';
import '../shelter_bottomnavbar.dart';

class ShelterManagementScreen extends StatefulWidget {
  final int selectedIconIndex;

  const ShelterManagementScreen({super.key, required this.selectedIconIndex});

  @override
  State<ShelterManagementScreen> createState() =>
      _ShelterManagementScreenState();
}

class _ShelterManagementScreenState extends State<ShelterManagementScreen> {
  late int _selectedIconIndex;

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              const Text(
                'Shelter Management',
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 80),
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "Manage Your Shelter",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              // Description Text
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  "Manage your shelter easily at the tip of your fingers.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 40),
              _buildManagementButton(
                context,
                Icons.volunteer_activism,
                'Manage Volunteering',
                'Review and approve volunteer applications.',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VolunteerManagementScreen(
                          selectedIconIndex: _selectedIconIndex),
                    ),
                  );
                },
              ),

              const SizedBox(height: 0),
              const Text(
                'Review and approve volunteer applications.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              _buildManagementButton(
                context,
                Icons.card_giftcard,
                'Manage Donations',
                'Monitor and update donation records for the shelter.',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManageDonationsScreen(
                        selectedIconIndex: _selectedIconIndex,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 0),
              const Text(
                'Monitor and update donation records for the shelter.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              _buildManagementButton(
                context,
                Icons.inventory,
                'Manage Stock',
                'Track and update available supplies for the shelter.',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ShelterStockManagement(
                        selectedIconIndex: _selectedIconIndex,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 0),
              const Text(
                'Track and update available supplies for the shelter.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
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

  Widget _buildManagementButton(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 12, 3, 108),
            borderRadius: BorderRadius.circular(10), // Rounded corners
          ),
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
