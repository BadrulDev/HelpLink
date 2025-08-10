import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:typed_data';

import '../../controller/loginstate.dart';
import '../../controller/stockmain_controller.dart';
import '../../model/stockmain_model.dart';

class AddItemPopup extends StatefulWidget {
  const AddItemPopup({super.key});

  @override
  AddItemPopupState createState() => AddItemPopupState();
}

class AddItemPopupState extends State<AddItemPopup> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _neededQuantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _neededQuantityController =
      TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final StockmainController controller = StockmainController(StockmainModel());
  final ImagePicker picker = ImagePicker();
  String _pickedImagePath = "";
  late final bytes;

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImagePath = pickedFile.path;
      });
      bytes = await File(pickedFile.path).readAsBytes();
      controller.setShelterItemImage(bytes);
    }
  }

  Future<void> _addItem(LoginState loginState) async {
    // Handle form submission logic here
    final String itemName = _itemNameController.text;
    final String neededQuantity = _neededQuantityController.text;
    final String price = _priceController.text;

    if (itemName.isNotEmpty &&
        neededQuantity.isNotEmpty &&
        price.isNotEmpty) {
      try {
        controller.setItemDetail(
            itemName, neededQuantity, price);
        await controller.insertShelterItem(bytes, loginState);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Item Updated!")));
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        // Clear the form
        _itemNameController.clear();
        _neededQuantityController.clear();
        _priceController.clear();
        _pickedImagePath = '';
        Navigator.pop(context, 1);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please Fill all the field")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Enter details for new items to track and manage the shelter\'s inventory.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Text(
                'Enter details for new items to track and manage the shelter\'s inventory.',
                style: TextStyle(
                  fontSize: 12.0,
                  color: Colors.grey,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 16.0),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Item Image',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: _pickedImagePath == ''
                      ? const Center(
                          child: Icon(
                            Icons.image,
                            color: Colors.grey,
                          ),
                        )
                      : Image.file(
                          File(_pickedImagePath),
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: 16.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Name',
                    style:
                        TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4.0),
                  TextField(
                    controller: _itemNameController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Needed Quantity',
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        TextField(
                          controller: _neededQuantityController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () => _addItem(loginState),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF0B036C), // Set background color using hex code
                  minimumSize: const Size(double.infinity, 50), // Set button size
                ),
                child: const Text(
                  'Add Item',
                  style:
                      TextStyle(color: Colors.white), // Set text color to white
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
