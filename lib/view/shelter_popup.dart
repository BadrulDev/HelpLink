import 'package:flutter/material.dart';
import 'dart:typed_data';

import 'package:provider/provider.dart';
import 'publicUser/donate.dart';
import 'publicUser/volunteer_signup.dart';
import '../controller/loginstate.dart';
import '../controller/shelterpage_controller.dart';
import '../model/shelterpage_model.dart';

class ShelterDetails extends StatefulWidget {
  final String shelterId;
  final String shelterName;
  final String shelterCapacity;
  final String address;
  final String isOn;
  final Uint8List shelterImage;
  final String phone;
  final double distance;

  const ShelterDetails(
      {super.key,
      required this.shelterId,
      required this.shelterName,
      required this.shelterCapacity,
      required this.address,
      required this.isOn,
      required this.shelterImage,
      required this.phone,
      required this.distance});

  @override
  ShelterDetailsState createState() => ShelterDetailsState();
}

class ShelterDetailsState extends State<ShelterDetails> {
  late Future<List<Map<String, dynamic>>> list;
  final ShelterpageController controller = ShelterpageController(ShelterpageModel());

  @override
  @override
  void initState() {
    super.initState();
    list = controller.getShelterDonationFlaggedItemFromAWS(widget.shelterId);
  }
  @override
  Widget build(BuildContext context) {
    String truncateText(String text, int maxLength) {
      if (text.length <= maxLength) return text;
      return '${text.substring(0, maxLength - 3)}...';
    }

    final loginState = Provider.of<LoginState>(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                // Set the desired border radius
                child: Image.memory(
                  widget.shelterImage,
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
                  decoration: BoxDecoration(
                    color: widget.isOn == '1' ? Colors.green : Colors.red,
                    // Background color
                    shape: BoxShape.circle, // Circular shape
                  ),
                  padding: const EdgeInsets.all(4.0),
                  // Adjust the padding to make the circle smaller
                  child: const Icon(
                    Icons.home,
                    size: 16.0, // Set the desired icon size
                    color: Colors.white, // Icon color
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    widget.shelterName,
                    style: const TextStyle(
                        fontSize: 20.0, fontWeight: FontWeight.bold),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text('${widget.distance.toStringAsFixed(2)} Km away',
                style: TextStyle(fontSize: 12.0)),
            SizedBox(height: 4.0),
            Container(
              padding: EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
              decoration: BoxDecoration(
                color: widget.isOn == '1' ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(12.0),
              ),
              //child: Text('Available',style: TextStyle(color: Colors.white, fontSize: 12)),
              child: widget.isOn == '1'
                  ? const Text('Available',
                      style: TextStyle(color: Colors.white, fontSize: 12))
                  : const Text('Closed for now',
                      style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
            const SizedBox(height: 10.0),
            Text(
              truncateText(widget.address, 50),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    // Add padding inside the container
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black), // Add border
                      borderRadius:
                          BorderRadius.circular(8.0), // Rounded corners
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Contact Number',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            Icon(Icons.arrow_outward,
                                color: Colors.indigo[900]), // Colored icon
                            const SizedBox(width: 8.0),
                            Text(
                              '0${widget.phone}',
                              style: const TextStyle(
                                  color:
                                      Colors.black), // Add blue color to text
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                // Add spacing between the two containers
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    // Add padding inside the container
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black), // Add border
                      borderRadius:
                          BorderRadius.circular(8.0), // Rounded corners
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Available Capacity',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          widget.shelterCapacity,
                          style: TextStyle(
                              color:
                                  Colors.indigo[900]), // Add blue color to text
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (!loginState.isSAdmin && loginState.isLoggedIn && widget.isOn == '1')
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Column(
                  children: [
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        // Add horizontal padding if needed
                        child: Text(
                          'Give hope. Make a difference today.',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                          ), // Optional: Adjust the font size if needed
                          textAlign: TextAlign
                              .center, // Center the text within the widget
                        ),
                      ),
                    ),
                    const SizedBox(height: 5.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          //width: MediaQuery.of(context).size.width * 0.4,
                          width: 180,
                          height: 40.0, // Set the desired height
                          child: ElevatedButton(
                            onPressed: () async {
                              var list = await controller.getShelterDonationFlaggedItemFromAWS(widget.shelterId);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DonatePage(
                                    shelterName: widget.shelterName,
                                    distance: '${widget.distance.toStringAsFixed(2)}KM away',
                                    list: list,
                                    shelterid: widget.shelterId,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.indigo[900], // Set the background color to blue
                              textStyle: const TextStyle(fontSize: 16.0), // Adjust the text size if needed
                            ),
                            child: const Text('Donate', style: TextStyle(fontFamily: 'Inter')),
                          ),
                        ),
                        const SizedBox(width: 16.0), // Spacing between buttons
                        SizedBox(
                          //width: MediaQuery.of(context).size.width * 0.4,
                          width: 180,
                          height: 40.0, // Set the desired height
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VolunteerSignup(
                                    shelterImage: widget.shelterImage,
                                    shelterId: widget.shelterId,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.indigo[900], // Set the background color to blue
                              textStyle: const TextStyle(fontSize: 16.0), // Adjust the text size if needed
                            ),
                            child: const Text('Volunteer',style: TextStyle(fontFamily: 'Inter')),
                          ),
                        ),
                      ],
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
