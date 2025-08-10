import 'package:flutter/material.dart';
import 'dart:typed_data';

import '../../controller/database.dart';
import 'specific_disaster_dialog.dart';

void showDisasterDialog(BuildContext context) {
  final Database db = Database(); //-------------------------create controller

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Report Nearby Disaster',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        fontFamily: 'Inter'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Help alert others. What do you see around you?',
                style: TextStyle(
                    fontSize: 10, color: Colors.grey, fontFamily: 'Inter'),
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: db.getCategoryFromAWS(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                        child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: 1.0,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.75,
                        child: Image.asset(
                          height: 200,
                          width: 200,
                          'assets/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ));
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}'),
                    );
                  } else if (snapshot.hasData) {
                    final disasters = snapshot.data!;
                    return GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: disasters
                          .map((disaster) => _buildMainDisasterTile(
                                context,
                                disaster['category_id']!,
                                disaster['category_name']!,
                                const Color.fromRGBO(26, 35, 126, 1),
                                disaster['category_image']!,
                              ))
                          .toList(),
                    );
                  } else {
                    return const Center(
                      child: Text('No data available'),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Helper to build a main disaster tile with an image and text.
Widget _buildMainDisasterTile(BuildContext context, String categoryId,
    String categoryName, Color color, Uint8List? categoryImage) {
  return GestureDetector(
    onTap: () {
      Navigator.of(context).pop();
      showSpecificDisasterDialog(context, categoryId, categoryName);
    },
    child: Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.memory(
            categoryImage!,
            height: 50,
            width: 50,
          ),
          const SizedBox(height: 8),
          Text(
            categoryName,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter'),
          ),
        ],
      ),
    ),
  );
}

/// Specific Disaster Dialog - Displays the specific disaster types for the selected main type.
void showSpecificDisasterDialog(
    BuildContext context, String categoryId, String categoryName) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return SpecificDisasterDialog(
        context,
        categoryId: categoryId,
        categoryName: categoryName,
      );
    },
  );
}
