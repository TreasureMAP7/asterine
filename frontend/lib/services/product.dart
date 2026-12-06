import 'package:image_picker/image_picker.dart';

import 'api.dart';

class ProductService {
  static const String _baseRoute = "/restaurants";
  static const String _childRoute = "/products";

  static Future<dynamic> getProducts(int restaurantId) async {
    return await ApiService.get('$_baseRoute/$restaurantId$_childRoute');
  }

  static Future<dynamic> getProductsByQuery(
    int restaurantId,
    String keyword,
  ) async {
    return await ApiService.get(
      '$_baseRoute/$restaurantId$_childRoute?search=$keyword',
    );
  }

  static Future<dynamic> createProduct({
    required int restaurantId,
    required Map<String, dynamic> data,
    XFile? image,
  }) async {
    final imageBytes = await image?.readAsBytes();

    return await ApiService.multiPartImage(
      '$_baseRoute/$restaurantId$_childRoute',
      data,
      'POST',
      image,
      imageBytes,
    );
  }

  static Future<dynamic> getProductById(int restaurantId, int productId) async {
    return await ApiService.get(
      '$_baseRoute/$restaurantId$_childRoute/$productId',
    );
  }

  static Future<dynamic> updateProduct(
    int restaurantId,
    int productId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.patch(
      '$_baseRoute/$restaurantId$_childRoute/$productId',
      data,
    );
  }

  static Future<dynamic> deleteProduct(int restaurantId, int productId) async {
    return await ApiService.delete(
      '$_baseRoute/$restaurantId$_childRoute/$productId',
    );
  }

  static Future<dynamic> updateProductImage(
    int restaurantId,
    int productId,
    XFile image,
  ) async {
    final imageBytes = await image.readAsBytes();

    return await ApiService.multiPartImage(
      '$_baseRoute/$restaurantId$_childRoute/$productId/image',
      {},
      'PATCH',
      image,
      imageBytes,
    );
  }
}
