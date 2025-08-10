import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';
import '../alert_popup.dart';
import 'admin_bottomnavbar.dart';

class AdminWriteEvent extends StatefulWidget {
  final int selectedIconIndex;

  const AdminWriteEvent({super.key, required this.selectedIconIndex});

  @override
  AdminWriteEventState createState() => AdminWriteEventState();
}

class AdminWriteEventState extends State<AdminWriteEvent> {
  final ShelterpageController controller = ShelterpageController(ShelterpageModel());
  late int _selectedIconIndex;

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _eventDateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedCategory;
  int _severityRating = 0;
  File? _selectedImage;
  late final bytes;

  // Implementing the _pickImage method
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
      bytes = await File(pickedImage.path).readAsBytes();
    }
  }

  void _onSeverityTap(int index) {
    setState(() {
      _severityRating = index;
    });
  }

  Future<void> _onPostEvent() async {
    if(_eventNameController.text.isEmpty ||
        _eventDateController.text.isEmpty ||
        _severityRating == 0 ||
        _descriptionController.text.isEmpty ||
        _selectedCategory == null ||
        _selectedCategory == '' ||
        _selectedImage!.path.isEmpty
    ){
      showErrorReportDialogWithText(context, 'Please Insert All The Field');
    }else{
      try{
        await controller.insertNews(_eventNameController.text, bytes, _descriptionController.text,  _severityRating.toString(), _selectedCategory!);
        showSuccessReportDialogPublic(context);
      }catch(e){
        showErrorReportDialogWithText(context, e.toString());
      }
    }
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
        _eventDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'News and Events',
          style: TextStyle(
              fontFamily: 'Inter', fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Event Summary",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            const Text("Make a recent event summary article.",
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: Colors.black54)),
            const SizedBox(height: 15),
            const Text("Event Name",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 5),
            TextField(
              controller: _eventNameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Event Starting Date",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 5),
            TextField(
              controller: _eventDateController,
              decoration: const InputDecoration(
                hintText: "DD/MM/YY",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.datetime,
              onTap: () => _selectDate(context),
            ),

            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Event Severity",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.bold,
                    )),
                Row(
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => _onSeverityTap(index + 1),
                      child: Icon(
                        Icons.circle,
                        color:
                        index < _severityRating ? Colors.red : Colors.grey,
                        size: 20,
                      ),
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 40),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: controller.getSubcategoryFromAWS(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text(''));
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No subcategory available'));
                } else {
                  List<DropdownMenuItem<String>> dropdownItems = snapshot.data!
                      .map((item) => DropdownMenuItem<String>(
                    value: item['subcategoryid'].toString(),
                    child: Text(
                      item['subcategory_name'].toString(),
                      style: const TextStyle(fontSize: 15),
                    ),
                  )).toList();

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Event Category",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        width: 180,
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _selectedCategory,
                          hint: const Text(
                            "Select Category",
                            style: TextStyle(fontSize: 14),
                          ),
                          items: dropdownItems,
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          },
                          underline: Container(
                            height: 1,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 30),
            const Text("Event Images",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: _selectedImage == null
                    ? const Center(
                      child: Icon(
                        Icons.image,
                        color: Colors.grey,
                      ),
                    )
                    : Image.file(
                      File(_selectedImage!.path),
                      fit: BoxFit.cover,
                    ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Event Description", // Title text for the field
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter event details here.',
              ),
              maxLines: 5, // Allows for multiline input
              keyboardType: TextInputType.multiline, // Multiline input keyboard
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _onPostEvent,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFF0B036C), // Set background color using hex code
                minimumSize: const Size(double.infinity, 50), // Set button size
              ),
              child: const Text(
                'Post News',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Inter',
                ), // Set text color to white
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdminCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index; // Update the selected icon
          });
        },
      ),
    );
  }
}
