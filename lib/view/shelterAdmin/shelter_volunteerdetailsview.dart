import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../controller/mngvolunteermain_controller.dart';
import '../../model/mngvolunteermain_model.dart';
import 'shelter_volunteerstatusconfirmation.dart';
import '../shelter_bottomnavbar.dart';

class VolunteerDetailsScreen extends StatefulWidget {
  final String name;
  final String phone;
  final String email;
  final String task;
  final String date;
  final String time;
  final String status;
  final Color statusColor;
  final int selectedIconIndex;
  final String volunteerId;
  final Uint8List? userImage;

  const VolunteerDetailsScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.email,
    required this.task,
    required this.date,
    required this.time,
    required this.status,
    required this.statusColor,
    required this.selectedIconIndex,
    required this.volunteerId,
    required this.userImage,
  });

  @override
  State<VolunteerDetailsScreen> createState() => _VolunteerDetailsScreenState();
}

class _VolunteerDetailsScreenState extends State<VolunteerDetailsScreen> {
  late String currentStatus;
  late int _selectedIconIndex;
  late String currentTask;
  final MngVolunteerMainController mngVolunteerController =
      MngVolunteerMainController(MngVolunteerMainModel());

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status;
    _selectedIconIndex = widget.selectedIconIndex;
    currentTask = widget.task; // Initialize current task
  }

  void showStatusConfirmationPopup() async {
    // Show dialog and wait for selected task result
    final selectedTask = await showDialog(
      context: context,
      builder: (context) => const StatusConfirmationPopup(),
    );

    if (selectedTask != null && selectedTask is String) {
      setState(() {
        currentTask = selectedTask; // Update currentTask
        currentStatus = "Approved"; // Set status to Approved
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Volunteer Details',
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
      body: SingleChildScrollView( // Makes the page scrollable
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: widget.userImage != null
                        ? MemoryImage(widget.userImage!)
                        : null,
                    child: widget.userImage == null
                        ? const Icon(Icons.person, size: 30, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Volunteer Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 10),
              buildInfoRow(Icons.phone, "Phone No", widget.phone),
              buildUnderline(),
              const SizedBox(height: 20),
              buildInfoRow(Icons.email, "Email", widget.email),
              buildUnderline(),
              const SizedBox(height: 20),
              buildInfoRow(Icons.work, "Task", currentTask),
              buildUnderline(),
              const SizedBox(height: 20),
              buildInfoRow(Icons.calendar_today, "Date", widget.date),
              buildUnderline(),
              const SizedBox(height: 20),
              buildInfoRow(Icons.access_time, "Time", widget.time),
              buildUnderline(),
              const SizedBox(height: 20),
              const Text(
                "Volunteer Status",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    "Current Status: ",
                    style: TextStyle(fontFamily: 'Inter'),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      currentStatus,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: currentStatus == "Pending"
                            ? Colors.orange
                            : currentStatus == "Approved"
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(
                color: Colors.grey,
                thickness: 1,
                height: 16,
              ),
              const SizedBox(height: 16),
              // Approve and Reject Buttons with Icons
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        showStatusConfirmationPopup();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check, // Tick icon
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Approve",
                            style: TextStyle(
                              color: Colors.white, // White text
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          currentStatus =
                          "Rejected"; // Update the status to "Rejected"
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.close, // X icon
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Reject",
                            style: TextStyle(
                              color: Colors.white, // White text
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: currentStatus == "Approved" || currentStatus == "Rejected"
                    ? ElevatedButton(
                  onPressed: () {
                    if (currentStatus == "Approved") {
                      mngVolunteerController.updateVolunteerAccept(
                          widget.volunteerId, currentTask);
                      Navigator.pop(context, "Approved");
                    } else if (currentStatus == "Rejected") {
                      mngVolunteerController
                          .updateVolunteerReject(widget.volunteerId);
                      Navigator.pop(context, "Rejected");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: Colors.white,
                    ),
                  ),
                )
                    : const SizedBox.shrink(), // Empty widget when condition is not met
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

  Widget buildInfoRow(IconData icon, String label, String data) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.blue, // Set the color to blue
        ),
        const SizedBox(width: 8),
        Text(
          "$label:",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              data,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ),
      ],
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
