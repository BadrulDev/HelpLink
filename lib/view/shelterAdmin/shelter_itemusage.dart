import 'package:flutter/material.dart';

import '../../controller/stockmain_controller.dart';
import '../../model/stockmain_model.dart';
import '../alert_popup.dart';

class ItemUsagePopup extends StatefulWidget {
  final String itemId;
  final int currentQty;

  const ItemUsagePopup({
    super.key, required this.itemId, required this.currentQty,
  });

  @override
  ItemUsagePopupState createState() => ItemUsagePopupState();
}

class ItemUsagePopupState extends State<ItemUsagePopup> {
  late int _itemUsage;
  final StockmainController controller = StockmainController(StockmainModel());

  @override
  void initState() {
    super.initState();
    _itemUsage = 0;
  }

  void _incrementUsage() {
    if(_itemUsage < widget.currentQty){
      setState(() {
        _itemUsage++;
      });
    }
  }

  void _decrementUsage() {
    setState(() {
      if (_itemUsage > 0) {
        _itemUsage--;
      }
    });
  }

  void _saveChanges() {
    try{
      controller.updateItemUsage(widget.itemId,_itemUsage);
      showSuccessReportDialogPublic(context);
    }catch(e){
      showErrorReportDialogWithText(context,e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Container(
          padding: EdgeInsets.all(16.0),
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
                  Text(
                    'Item Usage',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B036C),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove, color: Colors.blue),
                    onPressed: _decrementUsage,
                  ),
                  Text(
                    '$_itemUsage',
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add, color: Colors.blue),
                    onPressed: _incrementUsage,
                  ),
                ],
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _saveChanges,
                child: Text('Save Changes'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Color(0xFF0B036C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
