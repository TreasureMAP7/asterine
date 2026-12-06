import 'api.dart';

class StaffService {
  static const String _baseRoute = '/staff';

  static Future<dynamic> getAllStaff() async {
    return await ApiService.get(_baseRoute);
  }

  static Future<dynamic> getStaffByQuery(String keyword) async {
    return await ApiService.get('$_baseRoute?search=$keyword');
  }

  static Future<dynamic> getStaffById(int staffId) async {
    return await ApiService.get('$_baseRoute/$staffId');
  }

  static Future<dynamic> removeStaff(int staffId) async {
    return await ApiService.delete('$_baseRoute/$staffId');
  }
}
