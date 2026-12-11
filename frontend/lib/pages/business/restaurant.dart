import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/business/application_form.dart';
import 'package:frontend/pages/business/application_owner.dart';
import 'package:frontend/pages/business/restaurant_form.dart';
import 'package:frontend/pages/business/staff.dart';
import 'package:frontend/pages/business/statistics.dart';
import 'package:frontend/services/restaurant.dart';
import 'package:image_picker/image_picker.dart';

class BusinessRestaurantPage extends StatefulWidget {
  final int restaurantId;
  final String role;

  const new({super.key, required this.restaurantId, required this.role});

  @override
  State<BusinessRestaurantPage> createState() => _BusinessRestaurantPageState();
}

class _BusinessRestaurantPageState extends State<BusinessRestaurantPage> {
  Map<String, dynamic>? _restaurant;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRestaurant();
  }

  Future<void> _loadRestaurant() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await RestaurantService.getRestaurantById(
        widget.restaurantId,
      );

      if (!mounted) return;
      setState(() {
        _restaurant = response['data']['restaurant'];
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

  Future<void> _updateImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );

    if (image == null) return;

    setState(() => _isLoading = true);
    try {
      await RestaurantService.updateRestaurantImage(image);
      if (!mounted) return;
      await _loadRestaurant();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Restaurant image updated"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteRestaurant() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Restaurant?"),
        content: const Text(
          "This action is permanent. All associated data will be hidden. Are you sure?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await RestaurantService.deleteRestaurant();
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Restaurant deleted"),
            backgroundColor: Colors.red,
          ),
        );

        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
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
    if (_isLoading && _restaurant == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _restaurant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Restaurant")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error ?? "Restaurant not found"),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadRestaurant,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    final resto = _restaurant!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    resto['imageUrl'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: Icon(
                            Icons.restaurant,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                  if (widget.role == 'owner')
                    Positioned.fill(
                      child: Material(
                        color: Colors.black.withAlpha(0),
                        child: InkWell(
                          onTap: _updateImage,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withAlpha(180),
                                ],
                              ),
                            ),
                            child: const Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: EdgeInsets.all(12.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "Change Image",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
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
                    resto['name'] ?? 'Unnamed Restaurant',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    resto['description'] ?? 'No description',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        "${resto['averageRating'] ?? 0} (${resto['totalRatings'] ?? 0} ratings)",
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          resto['address'] ?? '-',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          resto['email'] ?? '-',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        resto['phone'] ?? '-',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.delivery_dining,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Delivery Fee: Rp ${_formatCurrency(resto['deliveryFee'])}",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                  const Divider(height: 40),
                  const Text(
                    "Management",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  if (widget.role == 'owner') ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.edit_outlined,
                        color: AppColor.businessMain,
                      ),
                      title: const Text("Edit Restaurant Info"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BusinessResFormPage(restaurant: resto),
                          ),
                        );
                        if (updated == true) _loadRestaurant();
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.assignment,
                        color: AppColor.businessMain,
                      ),
                      title: const Text("View Applications"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessResApplicationsPage(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.people_outline,
                        color: AppColor.businessMain,
                      ),
                      title: const Text("View Staff List"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessStaffPage(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.bar_chart_outlined,
                        color: AppColor.businessMain,
                      ),
                      title: const Text("View Statistics"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessStatisticsPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 32),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      title: const Text(
                        "Delete Restaurant",
                        style: TextStyle(color: Colors.red),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.red,
                      ),
                      onTap: _deleteRestaurant,
                    ),
                  ],

                  if (widget.role == 'staff') ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.bar_chart_outlined,
                        color: AppColor.businessMain,
                      ),
                      title: const Text("View Statistics"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessStatisticsPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 32),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.exit_to_app,
                        color: Colors.orange,
                      ),
                      title: const Text(
                        "Submit Resignation",
                        style: TextStyle(color: Colors.orange),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.orange,
                      ),
                      onTap: () async {
                        final resigned = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusinessAppFormPage(
                              restaurantId: widget.restaurantId,
                              type: 'resignation',
                            ),
                          ),
                        );
                        if (!mounted) return;
                        if (resigned == true) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Resignation submitted"),
                            ),
                          );
                        }
                      },
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
