import 'package:flutter/material.dart';

class DeleteConfirmationPopup extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteConfirmationPopup({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Center(
        // Center the title
        child: Text(
          'Confirm Delete?',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Inter',
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B036C),
          ),
        ),
      ),
      content: const Text(
        'Are you sure you want to delete this item?',
        style: TextStyle(color: Colors.black54),
        textAlign: TextAlign.center, // Center the content text
      ),
      actionsAlignment: MainAxisAlignment.center, // Center align actions
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 120, // Set the same width for both buttons
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 10), // Add spacing between buttons
            SizedBox(
              width: 140, // Set the same width for both buttons
              child: ElevatedButton(
                onPressed: () {
                  onDelete();
                  Navigator.pop(context, true); // Close the dialog
                },
                child: const Text('Delete Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
