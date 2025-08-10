import '../model/mngvolunteermain_model.dart';
import 'database.dart';

class MngVolunteerMainController {
  final MngVolunteerMainModel model;

  MngVolunteerMainController(this.model);

  Future<void> setShelterId(String shelterId) async {
    model.shelterId = shelterId;
  }

  Future<List<Map<String, dynamic>>> getVolunteerFromAWS() async {
    try {
      List<Map<String, dynamic>> volunteerList =
          await Database().getVolunteerFromAWS(model.shelterId);
      return volunteerList;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getTaskFromAWS() async {
    try {
      List<Map<String, dynamic>> taskList = await Database().getTaskFromAWS();
      return taskList;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<bool> updateVolunteerReject(String volunteerId) async {
    try {
      await Database().updateVolunteerReject(volunteerId);
      return true;
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to update. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occur');
      }
    }
  }

  Future<bool> updateVolunteerAccept(
      String volunteerId, String taskName) async {
    try {
      await Database().updateVolunteerAccept(volunteerId, taskName);
      return true;
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to update. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occur');
      }
    }
  }

  Future<void> insertUserVolunteer(String userid, String shelterid, String date, String time, String taskIdApllied) async {
    try {
      await Database().insertUserVolunteer(userid,shelterid,date,time,taskIdApllied);
    } catch (e) {
      if (e.toString().contains('Failed to insert')) {
        throw Exception('Failed to update. Please try again later.');
      } else {
        throw Exception('An Unexpected Error Occur');
      }
    }
  }
}
