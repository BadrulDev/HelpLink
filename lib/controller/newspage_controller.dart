import '../model/newspage_model.dart';
import 'database.dart';

class NewspageController {
  final newspageModel model;

  NewspageController(this.model);

  Future<List<Map<String, dynamic>>> getNewsFromAWS() async {
    try {
      List<Map<String, dynamic>> news = await Database().getNewsFromAWS();
      return news;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Map<String, dynamic>>> getAnnouncementFromAWS() async {
    try {
      List<Map<String, dynamic>> news =
          await Database().getAnnouncementFromAWS();
      return news;
    } catch (e) {
      throw Exception(e);
    }
  }
}
