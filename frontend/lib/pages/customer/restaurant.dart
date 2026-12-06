import 'package:flutter/material.dart';
import 'package:frontend/config/dummy.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/customer/cart.dart';
import 'package:frontend/services/cart_services.dart';

class CustomerRestaurantPage extends StatefulWidget {
  final int restaurantId;
  const new({super.key, required this.restaurantId});

  @override
  State<CustomerRestaurantPage> createState() => _CustomerRestaurantPageState();
}

class _CustomerRestaurantPageState extends State<CustomerRestaurantPage> {
  late List<Map<String, dynamic>> _products;
  late Map<String, dynamic> _restaurant;

  @override
  void initState() {
    super.initState();
    _restaurant = DummyData.restaurants.firstWhere(
      (r) => r['id'] == widget.restaurantId,
    );
    // TODO: Replace with API call: ApiService.get('/restaurants/${widget.restaurantId}/products')
    _products = DummyData.products
        .where((p) => p['restaurantId'] == widget.restaurantId)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (CartService().items.isEmpty) {
          if (context.mounted) Navigator.pop(context);
          return;
        }

        final bool? shouldPop = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text("Leave Restaurant?"),
            content: const Text(
              "You have items in your cart. Leaving will clear your cart. Are you sure?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  "Stay",
                  style: TextStyle(color: AppColor.customerMain),
                ),
              ),
              TextButton(
                onPressed: () {
                  CartService().clear();
                  Navigator.of(context).pop(true);
                },
                child: Text(
                  "Leave & Clear",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );

        if (shouldPop == true && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Image.network(
                  _restaurant['imageUrl'],
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _restaurant['name'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _restaurant['description'],
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const Divider(height: 32),
                    const Text(
                      "Menu",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.67,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final product = _products[index];
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            product['imageUrl'],
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Rp ${int.parse(product['price'].toString()).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    CartService().addItem(product);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "${product['name']} added to cart",
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColor.customerMain,
                                    minimumSize: const Size(0, 32),
                                  ),
                                  child: const Text(
                                    "Add",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }, childCount: _products.length),
              ),
            ),
          ],
        ),
        floatingActionButton: ValueListenableBuilder(
          valueListenable: CartService().itemsNotifier,
          builder: (context, cartItems, child) {
            return FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerCartPage(restaurant: _restaurant),
                ),
              ),
              icon: const Icon(Icons.shopping_cart),
              label: Text("Cart (${cartItems.length})"),
            );
          },
        ),
      ),
    );
  }
}
