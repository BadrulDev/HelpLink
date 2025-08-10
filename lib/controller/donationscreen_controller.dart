import '../model/donationscreen_model.dart';
import 'database.dart';

class DonationscreenController {
  final DonationScreenModel model;

  DonationscreenController(this.model);

  Future<void> setShelterId(String shelterId) async {
    model.shelterId = shelterId;
  }

  Future<void> setDonationId(String donationId) async {
    model.donationId = donationId;
  }

  Future<List<Map<String, dynamic>>> getTotalDonationDonatorFromAWS() async {
    try {
      List<Map<String, dynamic>> totalDonationDonator =
          await Database().getTotalDonationDonatorFromAWS(model.shelterId);
      return totalDonationDonator;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getDonationListFromAWS() async {
    try {
      List<Map<String, dynamic>> donationList =
          await Database().getDonationListFromAWS(model.shelterId);
      return donationList;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getDonationDetailsFromAWS() async {
    try {
      List<Map<String, dynamic>> donationDetails = await Database()
          .getDonationDetailFromAWS(model.shelterId, model.donationId);
      return donationDetails;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<bool> updateDonationDetails() async {
    try {
      await Database().updateDonationDetails(model.donationId);
      return true;
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to insert. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occur');
      }
    }
  }
}
