import '../model/submitReport_model.dart';
import 'database.dart';
import 'loginstate.dart';

class SubmitReportController {
  final SubmitReportModel model;

  SubmitReportController(this.model);

  void setSubcategoryId(String subcategoryId) {
    model.subcategoryId = subcategoryId;
  }

  void setlatitude(String latitude) {
    model.latitude = latitude;
  }

  void setlongitude(String longitude) {
    model.longitude = longitude;
  }

  void setseverity(String severity) {
    model.severity = severity;
  }

  Future<bool> createReport(LoginState loginState) async {
    try {
      await Database().createReport(model.subcategoryId, model.latitude,
          model.longitude, model.severity, loginState.loggedUserid);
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
