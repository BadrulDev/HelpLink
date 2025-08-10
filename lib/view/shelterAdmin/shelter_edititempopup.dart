import 'package:flutter/material.dart';
import '../../controller/stockmain_controller.dart';
import '../../model/stockmain_model.dart';
import '../alert_popup.dart';
import 'shelter_deleteitempopup.dart';

class EditItemPopup extends StatefulWidget {
  final String itemId;
  final String itemName;
  final int currQty;
  final int neededQty;
  final double price;

  const EditItemPopup({
    super.key,
    required this.itemName,
    required this.currQty,
    required this.neededQty,
    required this.price, required this.itemId,
  });

  @override
  EditItemPopupState createState() => EditItemPopupState();
}

class EditItemPopupState extends State<EditItemPopup> {
  late TextEditingController _itemNameController;
  late TextEditingController _currentQuantityController;
  late TextEditingController _neededQuantityController;
  late TextEditingController _priceController;
  final StockmainController controller = StockmainController(StockmainModel());

  @override
  void initState() {
    super.initState();
    _itemNameController = TextEditingController(text: widget.itemName);
    _currentQuantityController = TextEditingController(text: widget.currQty.toString());
    _neededQuantityController = TextEditingController(text: widget.neededQty.toString());
    _priceController = TextEditingController(text: widget.price.toString());
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _currentQuantityController.dispose();
    _neededQuantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if(_itemNameController.text != widget.itemName||
        _neededQuantityController.text != widget.neededQty.toString()||
        _priceController.text != widget.price.toString()
    ){
      try{
        int neededQuantity = int.parse(_neededQuantityController.text);
        double price = double.parse(_priceController.text);

        controller.updateItem(
          widget.itemId,
          _itemNameController.text,
          neededQuantity,
          price,
        );

        showSuccessReportDialogPublic(context);
      }catch(e){
        showErrorReportDialogWithText(context,e.toString());
      }
    }else{
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0), // Rounded corners
          ),
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Edit Item',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              const Text(
                'Update stock details to keep inventory accurate and up-to-date.',
                style: TextStyle(
                  fontSize: 12.0,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16.0),
              // Item Name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Name',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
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
              const SizedBox(height: 8.0),
              // Current Quantity
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Quantity',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  TextField(
                    controller: _currentQuantityController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    readOnly: true,
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              // Needed Quantity
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Needed Quantity',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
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
              const SizedBox(height: 8.0),
              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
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
              // Save Changes Button
              ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: const Color(0xFF0B036C), // Dark purple background
                  foregroundColor: Colors.white, // White text color
                ),
                child: const Text('Save Changes'),
              ),
              const SizedBox(height: 8.0),
              // Delete Item Button
              ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => DeleteConfirmationPopup(
                      onDelete: () {
                        controller.deleteItem(widget.itemId);
                        Navigator.of(context).pop(1);
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Delete Item'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
