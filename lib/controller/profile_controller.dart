import 'database.dart';
import 'loginstate.dart';

class ProfileController {
  Future<List<Map<String, dynamic>>> getProfileFromAWS(
      LoginState loginState) async {
    try {
      List<Map<String, dynamic>> userProfile =
          await Database().getProfileFromAWS(loginState.loggedUserid);
      if (userProfile.isEmpty) {
        throw Exception('An unexpected Error Occur');
      }
      return userProfile;
    } catch (e) {
      throw Exception('An unexpected Error Occur');
    }
  }
}
