import 'dart:async';

import 'package:flutter/material.dart';
import 'package:frontend/pages/customer/restaurant.dart';
import 'package:frontend/services/restaurant.dart';
import 'package:frontend/widget/restaurant_tile.dart';

class CustomerSearchPage extends StatefulWidget {
  final bool autoFocus;
  const new({super.key, this.autoFocus = false});

  @override
  State<CustomerSearchPage> createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends State<CustomerSearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _restaurants = [];
  bool _isLoading = false;
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadRestaurants({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = (search != null && search.isNotEmpty)
          ? await RestaurantService.getRestaurantByQuery(search)
          : await RestaurantService.getRestaurants();

      if (!mounted) return;
      setState(() {
        _restaurants = List<Map<String, dynamic>>.from(
          response['data']['restaurants'],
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

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _loadRestaurants(search: query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _controller,
            autofocus: widget.autoFocus,
            decoration: InputDecoration(
              hintText: "Search restaurants or address...",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (_controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _controller.clear();
                              _loadRestaurants();
                            },
                          )
                        : null),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
            onChanged: _onSearchChanged,
          ),
        ),
        Expanded(
          child: _isLoading && _restaurants.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : _restaurants.isEmpty
              ? const Center(child: Text("No restaurants found"))
              : ListView.builder(
                  itemCount: _restaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = _restaurants[index];
                    return RestaurantCard(
                      restaurant: restaurant,
                      compact: true,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CustomerRestaurantPage(
                            restaurantId: restaurant['id'],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
