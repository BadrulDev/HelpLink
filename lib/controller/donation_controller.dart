import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../model/donation_model.dart';
import 'database.dart';
import 'loginstate.dart';

class DonationController {
  final DonationModel model;

  DonationController(this.model);

  Future<List<Map<String, dynamic>>> getUserDonationFromAWS(
      LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userDonation =
          await Database().getUserDonationFromAWS(loginState.loggedUserid);
      return userDonation;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getDonationMoreFromAWS() async {
    LatLng currentLocation = await getLatLng();
    String latitude = currentLocation.latitude.toString();
    String longitude = currentLocation.longitude.toString();

    try {
      List<Map<String, dynamic>> donationMore =
          await Database().getDonationMoreFromAWS(latitude, longitude);
      return donationMore;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<LatLng> getLatLng() async {
    return model.getCurrentLocation();
  }
}
