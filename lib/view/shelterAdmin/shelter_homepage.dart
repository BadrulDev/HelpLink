//import library
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

// -Google Maps
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

//BottomNavBar
import '../../controller/homepage_controller.dart';
import '../../model/homepage_model.dart';
import '../disaster_popup.dart';
import '../shelter_bottomnavbar.dart';
import '../shelter_popup.dart';

class HomepageShelter extends StatefulWidget {
  const HomepageShelter({super.key});

  @override
  State<HomepageShelter> createState() => _HomepageShelterState();
}

class _HomepageShelterState extends State<HomepageShelter> {
  late GoogleMapController mapController;
  late LatLng _currentPosition;
  bool _isLoading = true;

  //loading screen
  late Timer _timer;
  double _opacity = 1.0;

  //navbar
  int _selectedIconIndex = 0;

  //shelterLocation
  final HomepageController controller = HomepageController(HomepageModel());
  late List<Map<String, dynamic>> shelterLocation;
  Set<Marker> shelterLocationMarker = {};

  //disasterLocation
  final Set<Polygon> _polygons = {};
  final Map<PolygonId, Map<String, dynamic>> _polygonData = {};
  int _polygonIdCounter = 0;
  late List<Map<String, dynamic>> futureDisasterLocation;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {
        _opacity = _opacity == 1.0 ? 0.5 : 1.0;
      });
    });
    if (Platform.isAndroid) {
      //_gcontroller.googleSignIn.signInSilently();
    }
    _initializeData();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (Platform.isAndroid)
            Center(
              child: _isLoading
                  ? AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: _opacity,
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
                  : SizedBox(
                      height: MediaQuery.of(context).size.height,
                      width: double.infinity, // Full width
                      child: GoogleMap(
                        onMapCreated: _onMapCreated,
                        initialCameraPosition: CameraPosition(
                          target: _currentPosition,
                          zoom: 12.0,
                        ),
                        markers: shelterLocationMarker,
                        polygons: _polygons,
                        onTap: _onMapTapped,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: false,
                      ),
                    ),
            ),
          if (Platform.isWindows)
            Center(
              child: _isLoading
                  ? AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: _opacity,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.75,
                        child: Image.asset(
                          height: 500,
                          width: 500,
                          'assets/SafeSpot2.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  : SizedBox(
                      //height: 400, // Set height of the map container
                      height: MediaQuery.of(context).size.height,
                      width: double.infinity, // Full width
                      child: const Center(
                        child: Text(
                            "Google Maps cant be display on current platform(Windows)"),
                      )),
            ),
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search for locations",
                prefixIcon: Icon(Icons.search, color: Colors.black),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ShelterCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }

  Future<void> _initializeData() async {
    try {
      // Fetch user's location
      final locationData = await Location().getLocation();
      _currentPosition = LatLng(locationData.latitude!, locationData.longitude!);

      // Get shelter locations and disaster polygons
      await _getShelterLocation(locationData.latitude!, locationData.longitude!);
      await createPolygonCoordinates(locationData.latitude!, locationData.longitude!);
    } catch (e) {
      debugPrint("Error initializing data: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getShelterLocation(double userLatitude, double userLongitude) async {
    try {
      shelterLocation = await controller.getShelterLocation(userLatitude, userLongitude);
      shelterLocationMarker.clear();
      shelterLocationMarker.add(Marker(
        markerId: const MarkerId('My Location'),
        position: _currentPosition,
        infoWindow: const InfoWindow(
          title: 'My Location',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(194),
      ));
      for (var row in shelterLocation) {
        shelterLocationMarker.add(Marker(
          markerId: MarkerId(row['shelterid']),
          position: LatLng(row['latitude'], row['longitude']),
          infoWindow: InfoWindow(
            title: row['shelter_name'],
            snippet: 'Lat: ${row['latitude']}, Lng: ${row['longitude']}',
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25.0),
                  ),
                ),
                builder: (context) => ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(25.0),
                  ),
                  child: FractionallySizedBox(
                    heightFactor: 0.8,
                    child: ShelterDetails(
                      shelterId: '${row['shelterid']}',
                      shelterName: '${row['shelter_name']}',
                      shelterCapacity: '${row['shelter_capacity']}',
                      address: '${row['address']}',
                      isOn: '${row['ison']}',
                      shelterImage: row['shelter_image'],
                      phone: '${row['phone']}',
                      distance: row['distance'],
                    ),
                  ),
                ),
              );
            },
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            row['ison'] == '1' ? 134 : BitmapDescriptor.hueRed,
          ),
        ));
      }
      setState(() {
        shelterLocationMarker;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fail to update latest Location: ${e.toString()}')));
      print(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> createPolygonCoordinates(double userLatitude, double userLongitude) async {
    futureDisasterLocation = await controller.getDisasterLocationFromAWS(userLatitude,userLongitude);

    for (var report in futureDisasterLocation) {
      final double latitude = report['latitude'];
      final double longitude = report['longitude'];

      const double kmOffset = 1 / 111.0; // ~0.009 degrees for 1 km

      // Calculate the four corners of the square
      final LatLng topLeft = LatLng(latitude + kmOffset, longitude - kmOffset);
      final LatLng topRight = LatLng(latitude + kmOffset, longitude + kmOffset);
      final LatLng bottomLeft = LatLng(latitude - kmOffset, longitude - kmOffset);
      final LatLng bottomRight = LatLng(latitude - kmOffset, longitude + kmOffset);

      final List<LatLng> polygonCoordinates = [
        topLeft,
        topRight,
        bottomRight,
        bottomLeft,
        topLeft, // Close the polygon
      ];

      final PolygonId polygonId = PolygonId(_polygonIdCounter.toString());
      _polygonIdCounter++;

      _polygons.add(
        Polygon(
          polygonId: polygonId,
          points: polygonCoordinates,
          strokeColor: Colors.red, // Customize color for individual polygons
          strokeWidth: 2,
          fillColor: Colors.red.withOpacity(0.3),
        ),
      );

      _polygonData[polygonId] = {
        'report_subcategoryId': report['report_subcategoryId'],
        'reportcount': report['reportcount'],
        'latitude': report['latitude'],
        'longitude': report['longitude'],
        'firstReport': report['firstReport'],
        'severity': report['severity'],
        'category_image': report['category_image'],
        'category_name': report['category_name'],
        'subcategory_name': report['subcategory_name'],
        'distance': report['distance'],
      };
    }

    setState(() {
      _polygons;
    });
  }

  Future<void> _onMapTapped(LatLng point) async {
    for (Polygon polygon in _polygons) {
      if (_isPointInPolygon(point, polygon.points)) {
        final polygonData = _polygonData[polygon.polygonId];
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25.0),
            ),
          ),
          builder: (context) => ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(25.0),
            ),
            child: FractionallySizedBox(
              heightFactor: 0.5,
              child: DisasterDetails(
                categoryName: polygonData?['category_name'],
                image: polygonData?['category_image'],
                firstReport: polygonData?['firstReport'],
                distance: polygonData?['distance'],
                severity: polygonData?['severity'],
                subcategoryName: polygonData?['subcategory_name'],
                reportCount: polygonData?['reportcount'],
              ),
            ),
          ),
        );
        break;
      }
    }
  }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      if (_rayCastIntersect(point, polygon[j], polygon[j + 1])) {
        intersectCount++;
      }
    }
    return (intersectCount % 2) == 1; // Odd intersections mean inside polygon
  }

  bool _rayCastIntersect(LatLng point, LatLng vertA, LatLng vertB) {
    double px = point.longitude,
        py = point.latitude,
        ax = vertA.longitude,
        ay = vertA.latitude,
        bx = vertB.longitude,
        by = vertB.latitude;
    if (ay > by) {
      ax = vertB.longitude;
      ay = vertB.latitude;
      bx = vertA.longitude;
      by = vertA.latitude;
    }
    if (py == ay || py == by) py += 0.00000001;
    if ((py > by || py < ay) || (px > max(ax, bx))) return false;
    if (px < min(ax, bx)) return true;

    double red = (ax != bx) ? ((by - ay) / (bx - ax)) : double.infinity;
    double blue = (ax != px) ? ((py - ay) / (px - ax)) : double.infinity;
    return (blue >= red);
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }
}
