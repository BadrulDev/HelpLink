import '../model/homepage_model.dart';
import 'database.dart';

class HomepageController {
  final HomepageModel model;

  HomepageController(this.model);

  void setReportId(String reportId) {
    model.reportId = reportId;
  }

  void setLatitude(String latitude) {
    model.latitude = latitude;
  }

  void setLongitude(String longitude) {
    model.longitude = longitude;
  }

  Future<List<Map<String, dynamic>>> getShelterLocation(double latitude, double longitude) async {
    try {
      List<Map<String, dynamic>> shelterLocation = await Database().getShelterLocation(latitude, longitude);
      return shelterLocation;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getDisasterLocationFromAWS(double latitude,double longitude) async {
    try {
      List<Map<String, dynamic>> userLogin = await Database().getDisasterLocationFromAWS(latitude,longitude);
      return userLogin;
    } catch (e) {
      throw Exception('Database connection failed. Please try again later.');
    }
  }

  Future<void> updateIsActive(String subcategory,double lat,double long)async {
    try {
      await Database().updateIsActive(subcategory,lat,long);
    } catch (e) {
      throw Exception('Database connection failed. Please try again later.');
    }
  }
}
