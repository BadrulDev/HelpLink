import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controller/loginstate.dart';
import '../../controller/mngvolunteermain_controller.dart';
import '../../model/mngvolunteermain_model.dart';
import '../alert_popup.dart';

class VolunteerSignup extends StatefulWidget {
  final Uint8List shelterImage;
  final String shelterId;

  const VolunteerSignup({
    super.key,
    required this.shelterImage,
    required this.shelterId
  });
  @override
  VolunteerSignupState createState() => VolunteerSignupState();
}

class VolunteerSignupState extends State<VolunteerSignup> {
  final MngVolunteerMainController controller = MngVolunteerMainController(MngVolunteerMainModel());
  String selectedTask = '';String selectedTaskId = '';
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();

  bool get isFormValid {
    return dateController.text.isNotEmpty &&
        timeController.text.isNotEmpty &&
        selectedTask.isNotEmpty;
  }

  @override
  void dispose() {
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != DateTime.now()) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      final now = DateTime.now();
      final selectedTime = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      setState(() {
        timeController.text = DateFormat('HH:mm:ss').format(selectedTime);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(''),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.memory(
                  widget.shelterImage,
                  width: 350,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Disaster Relief Volunteer Form',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text(
                              'Date',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ' *',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red),
                            ),
                          ],
                        ),
                        Theme(
                          data: Theme.of(context).copyWith(
                            primaryColor: Colors.black,
                          ),
                          child: TextField(
                            controller: dateController,
                            cursorColor:
                            Colors.black, // Change cursor color to black
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black),
                              ),
                            ),
                            onTap: () => _selectDate(context),
                            onChanged: (value) {
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text(
                              'Time',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ' *',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red),
                            ),
                          ],
                        ),
                        Theme(
                          data: Theme.of(context).copyWith(
                            primaryColor: Colors.black,
                          ),
                          child: TextField(
                            controller: timeController,
                            cursorColor:
                            Colors.black, // Change cursor color to black
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black),
                              ),
                            ),
                            onTap: () => _selectTime(context),
                            onChanged: (value) {
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Text(
                    'Volunteer Tasks',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    ' *',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: controller.getTaskFromAWS(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Text(''));
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No tasks available'));
                  } else {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: snapshot.data!.map((task) => _buildTaskCard(task['task_name'],task['taskId'])).toList(),
                    );
                  }
                },
              ),
              SizedBox(height: 16),
              Text(
                'Choose one task you would like to volunteer for. (alternatives may be suggested if full)',
                style: TextStyle(fontSize: 14, color: Colors.indigo[900]),
              ),
              SizedBox(height: 16),
              Center(
                child: ElevatedButton(
                  onPressed: isFormValid
                      ? () {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //       builder: (context) => VolunteerAppreciation()),
                    // );
                    try{
                      controller.insertUserVolunteer(
                          loginState.loggedUserid,
                          widget.shelterId,
                          dateController.text,
                          timeController.text,
                          selectedTaskId
                      );
                      showSuccessReportDialogPublic(context);
                    }catch(e){
                      showErrorReportDialogWithText(context,e.toString());
                    }
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[900],
                    minimumSize: const Size(150, 50), // Adjust the size of the button
                  ),
                  child: const Text(
                    'Submit',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(String task, String taskid) {
    bool isSelected = selectedTask == task;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTask = task;
          selectedTaskId = taskid;
        });
      },
      child: Card(
        color: isSelected ? Colors.indigo[900] : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            task,
            style: TextStyle(color: isSelected ? Colors.white : Colors.black),
          ),
        ),
      ),
    );
  }
}
