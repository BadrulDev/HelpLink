import 'dart:typed_data';

import 'package:google_maps_flutter_platform_interface/src/types/location.dart';

import '../model/shelterpage_model.dart';
import 'database.dart';

class ShelterpageController {
  final ShelterpageModel model;

  ShelterpageController(this.model);

  void setSelectedOption(String selectedOption) {
    model.selectedOption = selectedOption;
  }

  void setSelectedStatus(String selectedStatus) {
    model.selectedStatus = selectedStatus;
  }

  void setSelectedCategory(String selectedCategory) {
    model.selectedCategory = selectedCategory;
  }

  Future<LatLng> getLatLng() async {
    return model.getCurrentLocation();
  }

  Future<List<Map<String, dynamic>>> getShelterFromAWS() async {
    LatLng currentLocation = await getLatLng();
    String latitude = currentLocation.latitude.toString();
    String longitude = currentLocation.longitude.toString();

    String? conditionResult =
        model.conditionShelter(model.selectedOption, model.selectedStatus);
    try {
      List<Map<String, dynamic>> allShelter = await Database()
          .getShelterFromAWS(conditionResult, latitude, longitude);
      return allShelter;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getItemCategoryFromAWS() async {
    try {
      List<Map<String, dynamic>> itemCategory =
          await Database().getItemCategoryFromAWS();
      return itemCategory;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getShelterDonationFromAWS() async {
    LatLng currentLocation = await getLatLng();
    String latitude = currentLocation.latitude.toString();
    String longitude = currentLocation.longitude.toString();

    String? conditionResult = model.conditionDonation(model.selectedCategory);
    try {
      List<Map<String, dynamic>> shelterDonation = await Database()
          .getShelterDonationFromAWS(conditionResult, latitude, longitude);
      Future.delayed(const Duration(milliseconds: 100), () {
        // Do something
      });
      return shelterDonation;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getShelterDonationFlaggedItemFromAWS(
      String shelterid) async {
    try {
      List<Map<String, dynamic>> shelterDonationFlaggedItem =
          await Database().getShelterDonationFlaggedItemFromAWS(shelterid);
      Future.delayed(const Duration(milliseconds: 100), () {});
      return shelterDonationFlaggedItem;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<int> insertDonationIntoAWS(String shelterid, String userId) async {
    try {
      int donationId =
          await Database().insertDonationIntoAWS(shelterid, userId);
      return donationId;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> insertDonationDetailsIntoAWS(
      String donationId, String itemId, int quantity) async {
    try {
      await Database()
          .insertDonationDetailsIntoAWS(donationId, itemId, quantity);
      Future.delayed(const Duration(milliseconds: 100), () {});
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getShelterDetailFromAWS(String shelterId) async {
    try {
      List<Map<String, dynamic>> shelterDetail =
      await Database().getShelterDetailFromAWS(shelterId);
      return shelterDetail;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getShelterRequest() async {
    try {
      List<Map<String, dynamic>> shelterDetail = await Database().getShelterRequest();
      return shelterDetail;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateShelterStatus(String shelterId, int status) async {
    try {
      await Database().updateShelterStatus(shelterId,status);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSubcategoryFromAWS() async {
    try {
      List<Map<String, dynamic>> subCategoryList = await Database().getSubcategoryFromAWS();
      return subCategoryList;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> insertNews(String newstitle, Uint8List newsImage, String description, String severity, String subcategory) async {
    try {
      await Database().insertNews(newstitle,newsImage, description, severity,subcategory);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> insertAnnouncement(Uint8List newsImage) async {
    try {
      await Database().insertAnnouncement(newsImage);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> shelterRequestApproval(String shelterId,int approval) async {
    try {
      await Database().shelterRequestApproval(shelterId, approval);
    } catch (e) {
      throw Exception(e);
    }
  }
}
