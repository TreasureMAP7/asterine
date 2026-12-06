import 'api.dart';

class CategoryService {
  static const String _baseRoute = "/restaurants";
  static const String _childRoute = "/categories";

  static Future<dynamic> getCategories(int restaurantId) async {
    return await ApiService.get('$_baseRoute/$restaurantId$_childRoute');
  }

  static Future<dynamic> getCategoriesByQuery(
    int restaurantId,
    String keyword,
  ) async {
    return await ApiService.get(
      '$_baseRoute/$restaurantId$_childRoute?search=$keyword',
    );
  }

  static Future<dynamic> createCategory(
    int restaurantId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('$_baseRoute/$restaurantId$_childRoute', data);
  }

  static Future<dynamic> getCategoryById(
    int restaurantId,
    int categoryId,
  ) async {
    return await ApiService.get(
      '$_baseRoute/$restaurantId$_childRoute/$categoryId',
    );
  }

  static Future<dynamic> updateCategory(
    int restaurantId,
    int categoryId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.patch(
      '$_baseRoute/$restaurantId$_childRoute/$categoryId',
      data,
    );
  }

  static Future<dynamic> deleteCategory(
    int restaurantId,
    int categoryId,
  ) async {
    return await ApiService.delete(
      '$_baseRoute/$restaurantId$_childRoute/$categoryId',
    );
  }
}
