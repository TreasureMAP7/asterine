import 'package:file_picker/file_picker.dart';
import 'package:frontend/services/api.dart';

class ApplicationService {
  static const String _baseRoute = '/applications';

  static Future<dynamic> createApplications({
    required Map<String, dynamic> data,
    required PlatformFile file,
  }) async {
    return await ApiService.multiPartPDF(_baseRoute, data, 'POST', file);
  }

  static Future<dynamic> createResign({
    required Map<String, dynamic> data,
    required PlatformFile file,
  }) async {
    return await ApiService.multiPartPDF(
      '$_baseRoute/resign',
      data,
      'POST',
      file,
    );
  }

  static Future<dynamic> getApplications() async {
    return await ApiService.get(_baseRoute);
  }

  static Future<dynamic> getApplicationsByQuery(String keyword) async {
    return await ApiService.get('$_baseRoute?search=$keyword');
  }

  static Future<dynamic> getMyApp() async {
    return await ApiService.get('$_baseRoute/me');
  }

  static Future<dynamic> getAppById(int applicationId) async {
    return await ApiService.get('$_baseRoute/$applicationId');
  }

  static Future<dynamic> updateAppStatus(
    int applicationId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.patch('$_baseRoute/$applicationId/status', data);
  }
}
