import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/loginstate.dart';

class StatusConfirmation extends StatelessWidget {
  final VoidCallback onDelete;

  const StatusConfirmation({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Center(
        // Center the title
        child: Text(
          'Youre in Disaster Zone',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Inter',
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B036C),
          ),
        ),
      ),
      content: const Text(
        'is the disaster is still active?',
        style: TextStyle(color: Colors.black54),
        textAlign: TextAlign.center, // Center the content text
      ),
      actionsAlignment: MainAxisAlignment.center, // Center align actions
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 100, // Set the same width for both buttons
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Yes', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 10), // Add spacing between buttons
            SizedBox(
              width: 100, // Set the same width for both buttons
              child: ElevatedButton(
                onPressed: () {
                  onDelete();
                  if(loginState.isLoggedIn){
                    Navigator.pop(context, true);
                  }else{
                    Navigator.pop(context, false);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Safe', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}