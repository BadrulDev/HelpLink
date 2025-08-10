import 'dart:typed_data';
import 'package:flutter/material.dart';

class NewsDetails extends StatefulWidget {
  final String title;
  final String date;
  final Uint8List? image;
  final String description;
  final int severity;
  final String subName;

  const NewsDetails({
    super.key,
    required this.title,
    required this.date,
    required this.image,
    required this.description,
    required this.severity,
    required this.subName
  });

  @override
  NewsDetailsState createState() => NewsDetailsState();
}

class NewsDetailsState extends State<NewsDetails> {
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
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          if (widget.image != null)
                            Image.memory(
                              widget.image!,
                              width: 400,
                              fit: BoxFit.cover,
                            )
                          else
                            Image.asset(
                              'assets/logo.jpg',
                              width: 400,
                              fit: BoxFit.cover,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.title,
                      style:
                      const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Inter'),
                    ),
                    const SizedBox(height: 8),
                    Text(widget.date, style: const TextStyle(fontFamily: 'Inter'),),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Severity: '),
                        for (int i = 0; i < widget.severity; i++)
                          const Icon(Icons.circle, color: Colors.red, size: 16),
                        for (int i = widget.severity; i < 5; i++)
                          const Icon(Icons.circle, color: Colors.grey, size: 16),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Category: ${widget.subName}', style: const TextStyle(fontFamily: 'Inter')),
                    const SizedBox(height: 16),
                    Text(widget.description, style: const TextStyle(fontFamily: 'Inter')),
                  ],
                ),
              ),
              // SizedBox(height: 16),
              // Text(
              //   'View Other Events',
              //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              // ),
              // SizedBox(height: 8),
              // Container(
              //   height: 170,
              //   child: ListView(
              //     scrollDirection: Axis.horizontal,
              //     children: [
              //       _buildEventTile('Bushfire in Perak', '20 September 2024',
              //           'assets/bushfire.jpg'),
              //       _buildEventTile('Event 2', 'Description of event 2',
              //           'assets/shelter.jpg'),
              //       _buildEventTile('Event 3', 'Description of event 3',
              //           'assets/shelter.jpg'),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventTile(String title, String description, String imagePath) {
    return GestureDetector(
      onTap: () {
      },
      child: Container(
        width: 200,
        height: 300,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey, width: 1), // Outline border
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.asset(
                imagePath,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
