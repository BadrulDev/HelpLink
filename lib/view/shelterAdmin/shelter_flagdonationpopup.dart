import 'package:flutter/material.dart';

import '../../controller/stockmain_controller.dart';
import '../../model/stockmain_model.dart';
import '../alert_popup.dart';

class DonationDialog extends StatefulWidget {
  final String initOption;
  final String itemId;
  const DonationDialog({
    super.key,
    required this.initOption,
    required this.itemId
  });

  @override
  State<DonationDialog> createState() => _DonationDialogState();
}

class _DonationDialogState extends State<DonationDialog> {
  final StockmainController controller = StockmainController(StockmainModel());
  late String _selectedOption;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.initOption;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue.shade900,
              child: const Icon(
                Icons.flag,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 25.0),
            const Text(
              'Flag Item for Donation?',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 5.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Radio<String>(
                  value: 'Yes',
                  groupValue: _selectedOption,
                  onChanged: (value) {
                    setState(() {
                      _selectedOption = value!;
                    });
                  },
                ),
                const Text('Yes'),
                const SizedBox(width: 16.0),
                Radio<String>(
                  value: 'No',
                  groupValue: _selectedOption,
                  onChanged: (value) {
                    setState(() {
                      _selectedOption = value!;
                    });
                  },
                ),
                const Text('No'),
              ],
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {
                if(_selectedOption != widget.initOption){
                  String option = '';
                  if(_selectedOption == 'Yes'){
                    option = '1';
                  }else{
                    option = '0';
                  }
                  try{
                    controller.updateIsFlagged(widget.itemId, option);
                  }catch(e){
                    showErrorReportDialogWithText(context,e.toString());
                  }finally{
                    Navigator.pop(context, _selectedOption);
                  }
                }else{
                  Navigator.pop(context);
                }
              },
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
    );
  }
}
