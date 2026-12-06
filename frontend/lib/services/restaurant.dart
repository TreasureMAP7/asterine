import 'package:image_picker/image_picker.dart';

import 'api.dart';

class RestaurantService {
  static const String _baseRoute = '/restaurants';

  static Future<dynamic> getRestaurants() async {
    return await ApiService.get(_baseRoute);
  }

  static Future<dynamic> getRestaurantByQuery(String keyword) async {
    return await ApiService.get('$_baseRoute?search=$keyword');
  }

  static Future<dynamic> createRestaurant({
    required Map<String, dynamic> data,
    required XFile image,
  }) async {
    final imageBytes = await image.readAsBytes();

    return await ApiService.multiPartImage(
      _baseRoute,
      data,
      'POST',
      image,
      imageBytes,
    );
  }

  static Future<dynamic> getRestaurantById(int restaurantId) async {
    return await ApiService.get('$_baseRoute/$restaurantId');
  }

  static Future<dynamic> updateRestaurant(Map<String, dynamic> data) async {
    return await ApiService.patch('$_baseRoute/me', data);
  }

  static Future<dynamic> updateRestaurantImage(XFile image) async {
    final imageBytes = await image.readAsBytes();

    return await ApiService.multiPartImage(
      '$_baseRoute/me/image',
      {},
      'PATCH',
      image,
      imageBytes,
    );
  }

  static Future<dynamic> deleteRestaurant() async {
    return await ApiService.delete('$_baseRoute/me');
  }
}
