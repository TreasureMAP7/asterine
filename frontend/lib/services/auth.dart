import 'package:image_picker/image_picker.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'api.dart';

class AuthService {
  static const String _baseRoute = '/auth';

  static Future<dynamic> register(Map<String, dynamic> data) async {
    return await ApiService.post('$_baseRoute/register', data);
  }

  static Future<dynamic> login(Map<String, dynamic> data) async {
    final response = await ApiService.post('$_baseRoute/login', data);

    if (response is Map &&
        response['success'] == true &&
        response['data'] is Map &&
        response['data']['token'] is String) {
      await ApiService.saveAuth(response['data']['token']);
    }

    return response;
  }

  static Future<dynamic> getMe() async {
    return await ApiService.get('$_baseRoute/me');
  }

  static Future<dynamic> updateProfile(Map<String, dynamic> data) async {
    return await ApiService.patch('$_baseRoute/profile', data);
  }

  static Future<dynamic> changePassword(Map<String, dynamic> data) async {
    return await ApiService.patch('$_baseRoute/password', data);
  }

  static Future<dynamic> updateProfileImage(XFile image) async {
    final imageBytes = await image.readAsBytes();

    return await ApiService.multiPartImage(
      '$_baseRoute/profile/image',
      {},
      'PATCH',
      image,
      imageBytes,
    );
  }

  static Future<dynamic> deleteAccount() async {
    return await ApiService.delete('$_baseRoute/delete');
  }

  static Future<void> logout() async {
    await ApiService.logout();
  }

  static Future<Map<String, dynamic>?> getUserFromToken() async {
    final token = await ApiService.getToken();

    if (token == null || token.isEmpty) return null;

    try {
      if (JwtDecoder.isExpired(token)) return null;

      return JwtDecoder.decode(token);
    } catch (e) {
      return null;
    }
  }
}
