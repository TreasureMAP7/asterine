import 'package:flutter/material.dart';
import 'package:frontend/services/cart_services.dart';

class CustomerCartPage extends StatefulWidget {
  final Map<String, dynamic> restaurant;
  const new({super.key, required this.restaurant});

  @override
  State<CustomerCartPage> createState() => _CustomerCartPageState();
}

class _CustomerCartPageState extends State<CustomerCartPage> {
  final CartService _cart = CartService();

  @override
  Widget build(BuildContext context) {
    final deliveryFee = double.parse(
      widget.restaurant['deliveryFee'].toString(),
    );
    final grandTotal = _cart.total + deliveryFee;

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
                            onPressed: () {
                              _cart.updateQuantity(
                                item.product['id'],
                                item.quantity - 1,
                              );
                              setState(() {});
                            },
                          ),
                          Text("${item.quantity}"),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              _cart.updateQuantity(
                                item.product['id'],
                                item.quantity + 1,
                              );
                              setState(() {});
                            },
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
                        onPressed: () {
                          // TODO: Replace with API call: ApiService.post('/orders', {
                          //   context: "customer",
                          //   restaurantId: widget.restaurant['id'],
                          //   orderType: "delivery", // or pickup/walk_in
                          //   items: _cart.items.map((e) => {"productId": e.product['id'], "quantity": e.quantity}).toList(),
                          //   deliveryAddress: "User's saved address"
                          // })
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Order placed successfully! (Dummy Mode)",
                              ),
                            ),
                          );
                          _cart.clear();
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        child: const Text(
                          "Checkout Now",
                          style: TextStyle(color: Colors.white, fontSize: 16),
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
}
