import 'package:flutter/material.dart';

import '../../controller/mngvolunteermain_controller.dart';
import '../../model/mngvolunteermain_model.dart';

class StatusConfirmationPopup extends StatefulWidget {
  const StatusConfirmationPopup({super.key});

  @override
  StatusConfirmationPopupState createState() => StatusConfirmationPopupState();
}

class StatusConfirmationPopupState extends State<StatusConfirmationPopup> {
  String? selectedTask;
  final MngVolunteerMainController mngVolunteerController =
      MngVolunteerMainController(MngVolunteerMainModel());
  late Future<List<Map<String, dynamic>>> taskOptions;

  @override
  void initState() {
    super.initState();
    taskOptions = mngVolunteerController.getTaskFromAWS();
  }

  @override
  Widget build(BuildContext context) {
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
                  Navigator.pop(context); // Close popup
                },
              ),
            ),
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.blue.shade900,
              child: const Icon(
                Icons.help_outline,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Status Confirmation",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: taskOptions,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No tasks available');
                } else {
                  List<Map<String, dynamic>> tasks = snapshot.data!;
                  return Row(
                    children: [
                      const Text(
                        "Task Assignment: ",
                        style: TextStyle(fontSize: 16),
                      ),
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedTask,
                          isExpanded: true,
                          underline: Container(
                            height: 1,
                            color: Colors.blue,
                          ),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedTask =
                                  newValue; // Update the selected task
                            });
                          },
                          items: tasks.map<DropdownMenuItem<String>>((task) {
                            return DropdownMenuItem<String>(
                              value: task['task_name'],
                              child: Text(task['task_name']),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, selectedTask);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Save Changes",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}
