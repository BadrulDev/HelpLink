import '../model/personalinfo_model.dart';
import 'database.dart';
import 'loginstate.dart';

class PersonalinfoController {
  final PersonalinfoModel model;

  PersonalinfoController(this.model);

  Future<List<Map<String, dynamic>>> getPersonalInfoFromAWS(
      LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userDonation =
          await Database().getPersonalInfoFromAWS(loginState.loggedUserid);
      return userDonation;
    } catch (e) {
      throw Exception(e);
    }
  }
}
