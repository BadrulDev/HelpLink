import 'package:flutter/material.dart';
import 'dart:typed_data';



class DisasterDetails extends StatefulWidget {
  final String categoryName;
  final Uint8List image;
  final String firstReport;
  final String distance;
  final String severity;
  final String subcategoryName;
  final String reportCount;

  const DisasterDetails({
    super.key,
    required this.categoryName,
    required this.image,
    required this.firstReport,
    required this.distance,
    required this.severity,
    required this.subcategoryName,
    required this.reportCount,
  });

  @override
  DisasterDetailsState createState() => DisasterDetailsState();
}

class DisasterDetailsState extends State<DisasterDetails> {
  late final String formattedDistance;

  @override
  void initState() {
    super.initState();
    double distanceValue = double.parse(widget.distance);
    formattedDistance = distanceValue.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    String truncateText(String text, int maxLength) {
      if (text.length <= maxLength) return text;
      return '${text.substring(0, maxLength - 3)}...';
    }



    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: widget.image != null
                      ? Image.memory(
                    widget.image, // Replace with your image asset
                    width: MediaQuery.of(context).size.width * 0.4,
                    height: MediaQuery.of(context).size.width * 0.4,
                    fit: BoxFit.cover,
                  ) :Image.asset(
                    'assets/logo.png', // Replace with your image asset
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.width * 0.6,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8.0),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      size: 16.0,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      '${widget.categoryName} Related Disaster',
                      style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Text('First report - ${widget.firstReport}',
                style: const TextStyle(fontSize: 14.0),
              ),
              const SizedBox(height: 8.0),
              Text('Report Count - ${widget.reportCount}',
                style: const TextStyle(fontSize: 14.0),
              ),
              const SizedBox(height: 30.0),
              Text(
                truncateText('Distance:$formattedDistance KM away',50),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      padding:
                      const EdgeInsets.all(10.0), // Add padding inside the container
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black), // Add border
                        borderRadius: BorderRadius.circular(8.0), // Rounded corners
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Severity',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8.0),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                Icons.circle,
                                size: 12.0,
                                color: index < double.parse(widget.severity) ? Colors.red : Colors.grey,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0), // Add spacing between the two containers
                  Expanded(
                    child: Container(
                      padding:
                      EdgeInsets.all(8.0), // Add padding inside the container
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black), // Add border
                        borderRadius: BorderRadius.circular(8.0), // Rounded corners
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Hazard Category',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4.0),
                          Text(
                            widget.subcategoryName,
                            style: TextStyle(color: Colors.indigo[900]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

}
