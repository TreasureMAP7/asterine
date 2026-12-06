import 'package:flutter/material.dart';
import 'package:frontend/config/dummy.dart';
import 'package:frontend/pages/customer/restaurant.dart';
import 'package:frontend/widget/restaurant_tile.dart';

class CustomerHomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  // TODO: Replace with actual API call: ApiService.get('/restaurants')
  final List<Map<String, dynamic>> _restaurants = DummyData.restaurants;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _restaurants.length,
      itemBuilder: (context, index) {
        final restaurant = _restaurants[index];
        return Column(
          children: [
            RestaurantCard(
              restaurant: restaurant,
              compact: false,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CustomerRestaurantPage(restaurantId: restaurant['id']),
                ),
              ),
            ),
            SizedBox(height: 12),
          ],
        );
      },
    );
  }
}
