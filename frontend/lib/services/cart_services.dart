import 'package:flutter/material.dart';

class CartItem {
  final Map<String, dynamic> product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get price => double.parse(product['price'].toString());
  double get subtotal => price * quantity;
}

class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final ValueNotifier<List<CartItem>> itemsNotifier = ValueNotifier([]);

  List<CartItem> get items => itemsNotifier.value;

  void addItem(Map<String, dynamic> product) {
    final existingIndex = items.indexWhere(
      (item) => item.product['id'] == product['id'],
    );

    if (existingIndex != -1) {
      items[existingIndex].quantity++;
    } else {
      items.add(CartItem(product: product));
    }

    itemsNotifier.value = List.from(items);
  }

  void removeItem(int productId) {
    items.removeWhere((item) => item.product['id'] == productId);
    itemsNotifier.value = List.from(items);
  }

  void updateQuantity(int productId, int newQuantity) {
    final item = items.firstWhere((item) => item.product['id'] == productId);
    if (newQuantity <= 0) {
      removeItem(productId);
    } else {
      item.quantity = newQuantity;
      itemsNotifier.value = List.from(items);
    }
  }

  double get total => items.fold(0, (sum, item) => sum + item.subtotal);
  void clear() {
    items.clear();
    itemsNotifier.value = List.from(items);
  }
}
