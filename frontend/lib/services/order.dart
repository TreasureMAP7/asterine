import 'api.dart';

class OrderService {
  static const String _baseRoute = "/orders";

  static Future<dynamic> createOrder(Map<String, dynamic> data) async {
    return await ApiService.post(_baseRoute, data);
  }

  static Future<dynamic> getOrders(String scope) async {
    return await ApiService.get('$_baseRoute?scope=$scope');
  }

  static Future<dynamic> getOrdersByQuery(String scope, String keyword) async {
    return await ApiService.get('$_baseRoute?scope=$scope&search=$keyword');
  }

  static Future<dynamic> getOrderById(String scope, int orderId) async {
    return await ApiService.get('$_baseRoute/$orderId?scope=$scope');
  }

  static Future<dynamic> getOrderStatistics() async {
    return await ApiService.get('$_baseRoute/statistics');
  }

  static Future<dynamic> updateOrderStatus(
    int orderId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.patch('$_baseRoute/$orderId/status', data);
  }

  static Future<dynamic> cancelOrder(String scope, int orderId) async {
    return await ApiService.delete('$_baseRoute/$orderId?scope=$scope');
  }

  static Future<dynamic> rateOrder(
    int orderId,
    Map<String, dynamic> data,
  ) async {
    return await ApiService.post('$_baseRoute/$orderId/rating', data);
  }
}
