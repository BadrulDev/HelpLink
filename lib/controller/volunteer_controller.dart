import '../model/volunteer_model.dart';
import 'database.dart';
import 'loginstate.dart';

class VolunteerController {
  final VolunteerModel model;

  VolunteerController(this.model);

  Future<List<Map<String, dynamic>>> getUserVolunteering(
      LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userVolunteering =
          await Database().getUserVolunteering(loginState.loggedUserid);
      return userVolunteering;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getUserPastVolunteering(
      LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userPastVolunteering =
      await Database().getUserPastVolunteering(loginState.loggedUserid);
      return userPastVolunteering;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getTaskList(LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userPastVolunteering =
      await Database().getUserPastVolunteering(loginState.loggedUserid);
      return userPastVolunteering;
    } catch (e) {
      throw Exception(e);
    }
  }
}
