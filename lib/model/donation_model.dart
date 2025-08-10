import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class DonationModel {
  Future<LatLng> getCurrentLocation() async {
    final locationData = await Location().getLocation();
    LatLng currentPosition =
        LatLng(locationData.latitude!, locationData.longitude!);
    return currentPosition;
  }
}
