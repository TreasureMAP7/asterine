import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'https://asterine.vercel.app/api/v1';

  static const String _tokenKey = 'auth-token';

  static Future<void> saveAuth(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> decodeToken() async {
    final token = await getToken();

    if (token == null) return null;

    return JwtDecoder.decode(token);
  }

  static Future<bool> isTokenExpired() async {
    final token = await getToken();

    if (token == null || token.isEmpty) return true;

    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      return true;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map
        ? body['message'] == 'Validation failed'
              ? (body['errors'] as List)
                    .map(
                      (error) =>
                          '${(error['path'] as List).join('.').toUpperCase()}: ${error['message']}',
                    )
                    .join('\n')
              : body['message']?.toString()
        : null;

    throw Exception(message ?? 'Unexpected Error (${response.statusCode})');
  }

  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> multiPartImage(
    String endpoint,
    Map<String, dynamic> data,
    String method,
    XFile? image,
    Uint8List? imageBytes,
  ) async {
    final request = http.MultipartRequest(
      method,
      Uri.parse('$_baseUrl$endpoint'),
    );

    final headers = await _headers();

    headers.remove('Content-Type');
    request.headers.addAll(headers);

    request.fields.addAll(
      data.map((key, value) => MapEntry(key, value.toString())),
    );

    if (image != null && imageBytes != null) {
      final mimeType = image.mimeType ?? 'image/jpeg';
      final parts = mimeType.split('/');

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: image.name,
          contentType: MediaType(parts[0], parts[1]),
        ),
      );
    }

    final response = await request.send();
    return _handleResponse(await http.Response.fromStream(response));
  }

  static Future<dynamic> multiPartPDF(
    String endpoint,
    Map<String, dynamic> data,
    String method,
    PlatformFile? file,
  ) async {
    final request = http.MultipartRequest(
      method,
      Uri.parse('$_baseUrl$endpoint'),
    );

    final headers = await _headers();
    headers.remove('Content-Type');
    request.headers.addAll(headers);

    request.fields.addAll(
      data.map((key, value) => MapEntry(key, value.toString())),
    );

    if (file != null) {
      final bytes = await file.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: file.name,
          contentType: MediaType('application', 'pdf'),
        ),
      );
    }

    final response = await request.send();
    return _handleResponse(await http.Response.fromStream(response));
  }
}
