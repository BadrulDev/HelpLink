import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class ShelterpageModel {
  String selectedOption = '';
  String selectedStatus = '';
  String selectedCategory = '';

  String? conditionShelter(String option, String status) {
    if (option.isEmpty && status.isEmpty) {
      return null;
    } else if (option.isEmpty) {
      if (status == 'Active') {
        return "WHERE ison = 1 AND applystatus = 1";
      } else {
        return "WHERE ison = 0 AND applystatus = 1";
      }
    } else if (status.isEmpty) {
      if (option == 'Nearby') {
        return "WHERE distance < 10 AND applystatus = 1";
      } else {
        return "WHERE applystatus = 1";
      }
    } else {
      if (option == 'Nearby') {
        if (status == 'Active') {
          return "WHERE distance < 10 AND ison = 1 AND applystatus = 1";
        } else {
          return "WHERE distance < 10 AND ison = 0 AND applystatus = 1";
        }
      } else {
        if (status == 'Active') {
          return "WHERE ison = 1 AND applystatus = 1";
        } else {
          return "WHERE ison = 0 AND applystatus = 1";
        }
      }
    }
  }

  String? conditionDonation(String category) {
    if (category.isEmpty) {
      return null;
    } else {
      return "AND tblshelter_item.item_name = '$category'";
    }
  }

  Future<LatLng> getCurrentLocation() async {
    final locationData = await Location().getLocation();
    LatLng currentPosition =
        LatLng(locationData.latitude!, locationData.longitude!);
    return currentPosition;
  }
}
