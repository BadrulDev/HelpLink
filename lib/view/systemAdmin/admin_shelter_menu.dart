import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';
import '../alert_popup.dart';
import 'admin_bottomnavbar.dart';

class AdminShelterMenu extends StatefulWidget {
  final int selectedIconIndex;
  final String shelterId;
  final String shelterName;
  final String fullAddress;
  final String buildingNo;
  final String availableCapacity;
  final String city;
  final String state;
  final double latitude;
  final double longitude;


  const AdminShelterMenu({
    super.key,
    required this.shelterId,
    required this.selectedIconIndex,
    required this.shelterName,
    required this.fullAddress,
    required this.buildingNo,
    required this.availableCapacity,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
  });

  @override
  AdminShelterMenuState createState() => AdminShelterMenuState();
}

class AdminShelterMenuState extends State<AdminShelterMenu> {
  final ShelterpageController controller = ShelterpageController(ShelterpageModel());
  int _selectedIconIndex = 2;
  final TextEditingController shelterNameController = TextEditingController();
  final TextEditingController fullAddressController = TextEditingController();
  final TextEditingController buildingNoController = TextEditingController();
  final TextEditingController availableCapacityController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    shelterNameController.text = widget.shelterName;
    fullAddressController.text = widget.fullAddress;
    buildingNoController.text = widget.buildingNo;
    availableCapacityController.text = widget.availableCapacity;
    cityController.text = widget.city;
    stateController.text = widget.state;
  }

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
        title: const Text('Shelters', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Approve Shelters',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 0),
              const Text(
                'Approve new shelters',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Shelter Name:',
                      style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: shelterNameController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      style: const TextStyle(fontSize: 12.0),
                      readOnly: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Full Address:  ',
                      style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: fullAddressController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      style: const TextStyle(fontSize: 12.0),
                      readOnly: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Building No:',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 200, // Set the desired width
                          height: 40, // Set the desired height
                          child: TextField(
                            controller: buildingNoController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(fontSize: 12.0),
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available Capacity:',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 200, // Set the desired width
                          height: 40, // Set the desired height
                          child: TextField(
                            controller: availableCapacityController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(fontSize: 12.0),
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('City:',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 200, // Set the desired width
                          height: 40, // Set the desired height
                          child: TextField(
                            controller: cityController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(fontSize: 12.0),
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('State:',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          width: 200, // Set the desired width
                          height: 40, // Set the desired height
                          child: TextField(
                            controller: stateController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            style: const TextStyle(fontSize: 12.0),
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(widget.latitude, widget.longitude),
                    zoom: 12.0,
                  ),
                  markers: {
                    Marker(
                      markerId: MarkerId(widget.shelterId),
                      position: LatLng(widget.latitude, widget.longitude),
                      infoWindow: InfoWindow(
                        title: widget.shelterName,
                      ),
                    ),
                  },
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      try{
                        controller.shelterRequestApproval(widget.shelterId, 1);
                        showSuccessReportDialogPublic(context);
                      }catch(e){
                        showErrorReportDialogWithText(context,e.toString());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.green, // Text color
                      minimumSize: const Size(130, 40),
                    ),
                    child: const Text('Approve'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      try{
                        controller.shelterRequestApproval(widget.shelterId, 2);
                        showSuccessReportDialogPublic(context);
                      }catch(e){
                        showErrorReportDialogWithText(context,e.toString());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.red, // Text color
                      minimumSize: const Size(130, 40),
                    ),
                    child: const Text('Reject'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AdminCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }
}
