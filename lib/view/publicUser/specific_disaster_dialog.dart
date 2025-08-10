import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:provider/provider.dart';

import '../../controller/database.dart';
import '../../controller/loginstate.dart';
import '../../controller/submitReport_controller.dart';
import '../../model/submitReport_model.dart';

class SpecificDisasterDialog extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const SpecificDisasterDialog(BuildContext context,
      {super.key, required this.categoryId, required this.categoryName});

  @override
  SpecificDisasterDialogState createState() => SpecificDisasterDialogState();
}

class SpecificDisasterDialogState extends State<SpecificDisasterDialog> {
  String? selectedDisaster;
  int selectedSeverity = 0; // Initialize with a default value
  late GoogleMapController mapController;
  late Marker _currentLocationMarker;
  late LatLng _currentPosition;
  LatLng? pinnedLocation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    final SubmitReportController _reportcontroller =
        SubmitReportController(SubmitReportModel());

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report Nearby Disaster',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 4),
              Text(
                'Help alert others. What do you see around you?',
                style: TextStyle(fontSize: 8, color: Colors.grey),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
          ),
        ],
      ),
      content: SizedBox(
        height: 550,
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.categoryName}-Related Disasters',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            FutureBuilder<List<Widget>>(
              future: _getSpecificDisasters(widget.categoryId),
              builder:
                  (BuildContext context, AsyncSnapshot<List<Widget>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 3.0,
                  );
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No disasters found.'));
                }
                return GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 3.0,
                  children: snapshot.data!,
                );
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Pin your location',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: _isLoading
                    ? AnimatedOpacity(
                        duration: const Duration(milliseconds: 500),
                        opacity: 1.0,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.75,
                          child: Image.asset(
                            height: 500,
                            width: 500,
                            'assets/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    : GoogleMap(
                        onMapCreated: _onMapCreated,
                        initialCameraPosition: CameraPosition(
                          target:
                              _currentPosition, // Set the initial fixed position
                          zoom: 16.0,
                        ),
                        markers: {_currentLocationMarker},
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        onTap: (LatLng point) {
                          setState(() {
                            pinnedLocation = point;
                            _currentLocationMarker = Marker(
                              markerId: const MarkerId('pinned_location'),
                              position: point,
                              infoWindow: const InfoWindow(
                                title: 'Pinned Location',
                              ),
                            );
                          });
                          //pinnedLocation = point;
                        },
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 80,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(26, 35, 126, 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rate Severity',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSeverity = index + 1;
                          });
                        },
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: selectedSeverity > index
                              ? Colors.red
                              : Colors.grey,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  const Text(
                    'Ensure all details are correct before submitting your report',
                    style: TextStyle(fontSize: 8, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (selectedDisaster != null && selectedSeverity > 0) {
                        Navigator.pop(context);
                        try {
                          _reportcontroller.setSubcategoryId(selectedDisaster!);
                          _reportcontroller.setlatitude((pinnedLocation?.latitude ??_currentPosition.latitude).toString());
                          _reportcontroller.setlongitude((pinnedLocation?.longitude ??_currentPosition.longitude).toString());
                          _reportcontroller.setseverity(selectedSeverity.toString());
                          _reportcontroller.createReport(loginState);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                      'Thanks for submitting your report')
                                )
                              );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())));
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Please select a disaster type and severity.')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(26, 35, 126, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Submit Report',
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<Widget>> _getSpecificDisasters(String categoryId) async {
    List<Map<String, dynamic>> subcategory = [];
    subcategory = await Database().getSubCategoryFromAWS(categoryId);
    final options = <String, String>{};
    for (var row in subcategory) {
      String displayName = row['subcategory_name']?.toString() ?? '...';
      String actualValue = row['subcategoryid']?.toString() ?? '';
      options[displayName] = actualValue;
    }

    return options.entries
        .map((entry) => _buildSpecificDisasterTile(entry.key, entry.value))
        .toList();
  }

  Widget _buildSpecificDisasterTile(String displayName, String actualValue) {
    final isSelected = selectedDisaster == actualValue;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDisaster = isSelected ? null : actualValue;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.indigo[900] : Colors.indigo[900],
          border: Border.all(
            color:
                isSelected ? const Color.fromRGBO(255, 0, 0, 1.0) : Color.fromRGBO(26, 35, 126, 1.0),
            width: 2.0, // Set the border width
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            displayName,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> _getCurrentLocation() async {
    try {
      final locationData = await Location().getLocation();
      setState(() {
        _currentPosition =
            LatLng(locationData.latitude!, locationData.longitude!);
        pinnedLocation = _currentPosition;
        _currentLocationMarker = Marker(
          markerId: const MarkerId('current_location'),
          position: _currentPosition,
          draggable: true,
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
