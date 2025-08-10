import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';
import '../alert_popup.dart';
import 'admin_bottomnavbar.dart';

class NewsPostAuthority extends StatefulWidget {
  final int selectedIconIndex;

  const NewsPostAuthority({
    super.key,
    required this.selectedIconIndex
  });

  @override
  NewsPostAuthorityState createState() => NewsPostAuthorityState();
}

class NewsPostAuthorityState extends State<NewsPostAuthority> {
  final ShelterpageController controller = ShelterpageController(ShelterpageModel());
  late int _selectedIconIndex;
  late final bytes;

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  @override
  void dispose() {
    super.dispose();
  }

  File? _selectedImage;

  // Implementing the _pickImage method
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage =
    await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
      bytes = await File(pickedImage.path).readAsBytes();
    }
  }

  void _postAnnouncement() {
    if(_selectedImage!=null){
      try{
        controller.insertAnnouncement(bytes);
        showSuccessReportDialogPublic(context);
      }catch(e){
        showErrorReportDialogWithText(context,e.toString());
      }
    }else{
      showErrorReportDialogWithText(context,"Please Insert Image");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_outlined),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Authority Announcement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            const Text(
              'Post announcements from the government.',
              style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  color: Colors.black54),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _postAnnouncement,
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
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }
}
