import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/customer/cart.dart';
import 'package:frontend/services/auth.dart';
import 'package:frontend/services/cart_services.dart';
import 'package:frontend/services/product.dart';
import 'package:frontend/services/restaurant.dart';

class CustomerRestaurantPage extends StatefulWidget {
  final int restaurantId;
  const new({super.key, required this.restaurantId});

  @override
  State<CustomerRestaurantPage> createState() => _CustomerRestaurantPageState();
}

class _CustomerRestaurantPageState extends State<CustomerRestaurantPage> {
  Map<String, dynamic>? _restaurant;
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  String? _error;
  int? _userRestaurantId;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await AuthService.getMe();
      if (!mounted) return;
      setState(() {
        _userRestaurantId = userData['data']['user']?['restaurantId'];
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final restoRes = await RestaurantService.getRestaurantById(
        widget.restaurantId,
      );
      final prodRes = await ProductService.getProducts(widget.restaurantId);

      if (!mounted) return;
      setState(() {
        _restaurant = restoRes['data']['restaurant'];
        _products = List<Map<String, dynamic>>.from(
          prodRes['data']['products'],
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _formatCurrency(dynamic value) {
    final amount = double.tryParse(value.toString()) ?? 0;
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _restaurant == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error ?? "Restaurant not found",
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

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
                  _restaurant!['imageUrl'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.restaurant,
                        size: 40,
                        color: Colors.grey,
                      ),
                    );
                  },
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
                      _restaurant!['name'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _restaurant!['description'],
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
                  childAspectRatio: 0.61,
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
                            product['imageUrl'] ?? '',
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: double.infinity,
                                height: 120,
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.restaurant,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              );
                            },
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
                                "Rp ${_formatCurrency(product['price'])}",
                                style: TextStyle(
                                  color: AppColor.customerMain,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Stock: ${product['stock']} left",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w200,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              _userRestaurantId == widget.restaurantId
                                  ? SizedBox()
                                  : product['stock'] <= 0
                                  ? SizedBox()
                                  : SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          CartService().addItem(product);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "${product['name']} added to cart",
                                              ),
                                              duration: const Duration(
                                                seconds: 1,
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColor.customerMain,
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
                  builder: (_) => CustomerCartPage(restaurant: _restaurant!),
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
