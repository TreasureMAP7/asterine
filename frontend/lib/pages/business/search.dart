import 'dart:async';

import 'package:flutter/material.dart';
import 'package:frontend/pages/business/restaurant_detail.dart';
import 'package:frontend/services/restaurant.dart';
import 'package:frontend/widget/restaurant_tile.dart';

class BusinessSearchPage extends StatefulWidget {
  final bool autoFocus;
  const new({super.key, this.autoFocus = false});

  @override
  State<BusinessSearchPage> createState() => _BusinessSearchPageState();
}

class _BusinessSearchPageState extends State<BusinessSearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _restaurants = [];
  bool _loading = false;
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
      _loading = true;
      _error = null;
    });

    try {
      final response = search != null && search.isNotEmpty
          ? await RestaurantService.getRestaurantByQuery(search)
          : await RestaurantService.getRestaurants();

      if (!mounted) return;

      setState(() {
        _restaurants = List<Map<String, dynamic>>.from(
          response['data']['restaurants'],
        );
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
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
              hintText: "Search restaurants to apply...",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
            onChanged: _onSearchChanged,
          ),
        ),
        Expanded(child: _content()),
      ],
    );
  }

  Widget _content() {
    if (_loading && _controller.text.isNotEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Search failed',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _loadRestaurants(search: _controller.text),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_restaurants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _controller.text.isEmpty
                  ? 'Start searching'
                  : 'No restaurants found',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _controller.text.isEmpty
                  ? 'Type to search restaurants'
                  : 'Try different keywords',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _restaurants.length,
      itemBuilder: (context, index) {
        final resto = _restaurants[index];
        return RestaurantCard(
          restaurant: resto,
          compact: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessResDetailPage(restaurantId: resto['id']),
            ),
          ),
        );
      },
    );
  }
}
