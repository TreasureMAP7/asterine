import 'package:flutter/material.dart';
import 'package:frontend/services/auth.dart';
import 'package:frontend/services/cart_services.dart';
import 'package:frontend/services/order.dart';

class CustomerCartPage extends StatefulWidget {
  final Map<String, dynamic> restaurant;
  const new({super.key, required this.restaurant});

  @override
  State<CustomerCartPage> createState() => _CustomerCartPageState();
}

class _CustomerCartPageState extends State<CustomerCartPage> {
  final CartService _cart = CartService();
  bool _isCheckingOut = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shopping Cart")),
      body: ValueListenableBuilder(
        valueListenable: CartService().itemsNotifier,
        builder: (context, cartItems, child) {
          if (cartItems.isEmpty) {
            return const Center(child: Text("Your cart is empty"));
          }

          final deliveryFee = double.parse(
            widget.restaurant['deliveryFee'].toString(),
          );
          final currentTotal = cartItems.fold(
            0.0,
            (sum, item) => sum + item.subtotal,
          );
          final grandTotal = currentTotal + deliveryFee;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: _cart.items.length,
                  itemBuilder: (context, index) {
                    final item = _cart.items[index];
                    return ListTile(
                      title: Text(item.product['name']),
                      subtitle: Text(
                        "Rp ${item.price.toStringAsFixed(0)} x ${item.quantity}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => _cart.updateQuantity(
                              item.product['id'],
                              item.quantity - 1,
                            ),
                          ),
                          Text("${item.quantity}"),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => _cart.updateQuantity(
                              item.product['id'],
                              item.quantity + 1,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Subtotal"),
                        Text("Rp ${currentTotal.toStringAsFixed(0)}"),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Delivery Fee"),
                        Text("Rp ${deliveryFee.toStringAsFixed(0)}"),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          "Rp ${grandTotal.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        // ✅ CHANGED: Handle loading state
                        onPressed: _isCheckingOut
                            ? null
                            : () => _checkout(currentTotal, deliveryFee),
                        child: _isCheckingOut
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Checkout Now",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _checkout(double subtotal, double deliveryFee) async {
    setState(() => _isCheckingOut = true);

    try {
      final userData = await AuthService.getMe();
      final user = userData['data']['user'] ?? userData['user'] ?? {};

      final orderPayload = {
        'context': 'customer',
        'restaurantId': widget.restaurant['id'],
        'orderType': 'delivery',

        'items': _cart.items
            .map(
              (e) => {
                'productId': e.product['id'],
                'quantity': e.quantity,
                'note': 'Server with the best quality', // TODO: NOTE
              },
            )
            .toList(),

        'customerName': user['username'] ?? 'Customer Name',
        'customerPhone': user['phone'] ?? '081234567890',
        'customerEmail': user['email'] ?? 'customer@example.com',

        // TODO: DELIVERY ADDRESS AND NOTE
        'deliveryAddress': 'Jl. Sudirman No. 10, Jakarta (Hardcoded for now)',
        'note': 'Please ring the doorbell (Hardcoded for now)',
      };

      await OrderService.createOrder(orderPayload);

      if (!mounted) return;

      _cart.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order placed successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }
}
