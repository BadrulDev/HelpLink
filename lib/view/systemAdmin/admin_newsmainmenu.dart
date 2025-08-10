import 'package:flutter/material.dart';

import 'admin_bottomnavbar.dart';
import 'admin_newspostauthority.dart';
import 'admin_newswriteevent.dart';

class AdminNewsMenu extends StatefulWidget {
  final int selectedIconIndex;

  const AdminNewsMenu({
    super.key,
    required this.selectedIconIndex
  });

  @override
  State<AdminNewsMenu> createState() => _AdminNewsMenuState();
}

class _AdminNewsMenuState extends State<AdminNewsMenu> {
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
                'News and Events',
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 130),
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    "Create your Post",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 30,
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
                  "Share updates that matter. Inform, inspire and empower the community.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 40),
              _buildManagementButton(context,Icons.edit_note,
                'Event Summary',
                'Make a recent event summary article.',() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminWriteEvent(
                        selectedIconIndex:
                        _selectedIconIndex, // Passing the required argument
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 0),
              const Text(
                'Make a recent event summary article.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              _buildManagementButton(
                context,
                Icons.post_add,
                'Authority Announcement',
                'Post announcements from the government.',
                    () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewsPostAuthority(
                        selectedIconIndex:
                        _selectedIconIndex, // Passing the required argument
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 0),
              const Text(
                'Post announcements from the government.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 30),
            ],
          ),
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

  Widget _buildManagementButton(BuildContext context,IconData icon,String title,String description, VoidCallback onTap) {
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
