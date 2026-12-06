import 'package:flutter/material.dart';
import 'package:frontend/config/dummy.dart';
import 'package:frontend/pages/customer/restaurant.dart';

class CustomerSearchPage extends StatefulWidget {
  final bool autoFocus;
  const new({super.key, this.autoFocus = false});

  @override
  State<CustomerSearchPage> createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends State<CustomerSearchPage> {
  final TextEditingController _controller = TextEditingController();
  // TODO: Replace with actual API state management
  List<Map<String, dynamic>> _filteredRestaurants = DummyData.restaurants;

  void _filter(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredRestaurants = DummyData.restaurants;
      } else {
        _filteredRestaurants = DummyData.restaurants
            .where(
              (resto) =>
                  resto['name'].toLowerCase().contains(query.toLowerCase()) ||
                  resto['address'].toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
    // TODO: Replace local filtering with API call: ApiService.get('/restaurants?search=$query')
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _filter,
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filteredRestaurants.length,
            itemBuilder: (context, index) {
              final resto = _filteredRestaurants[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(resto['imageUrl']),
                ),
                title: Text(resto['name']),
                subtitle: Text(resto['address']),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerRestaurantPage(restaurantId: resto['id']),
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
