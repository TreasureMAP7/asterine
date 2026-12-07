import 'package:flutter/material.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/business/application.dart';
import 'package:frontend/pages/business/category.dart';
import 'package:frontend/pages/business/home.dart';
import 'package:frontend/pages/business/order.dart';
import 'package:frontend/pages/business/product.dart';
import 'package:frontend/pages/business/profile.dart';
import 'package:frontend/pages/business/restaurant.dart';
import 'package:frontend/pages/business/restaurant_form.dart';
import 'package:frontend/pages/business/search.dart';
import 'package:frontend/pages/welcome.dart';
import 'package:frontend/services/auth.dart';

class BusinessMainPage extends StatefulWidget {
  const new({super.key});

  @override
  State<BusinessMainPage> createState() => _BusinessMainPageState();
}

class _BusinessMainPageState extends State<BusinessMainPage> {
  Map<String, dynamic>? user;
  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final result = await AuthService.getMe();
      if (!mounted) return;
      setState(() {
        user = result["data"]["user"];
      });
    } catch (e) {
      if (!mounted) return;
      await AuthService.logout();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const WelcomePage()),
        (route) => false,
      );
    }
  }

  List<Widget> _getPages() {
    final role = user?['role'] ?? 'user';
    if (role == 'owner' || role == 'staff') {
      final int restoId = user!['restaurantId'];

      return [
        BusinessProductPage(restaurantId: restoId),
        BusinessCategoryPage(restaurantId: restoId),
        BusinessOrderPage(),
        BusinessRestaurantPage(restaurantId: restoId, role: role),
        BusinessProfilePage(),
      ];
    } else {
      return [
        BusinessHomePage(),
        BusinessSearchPage(),
        BusinessApplicationPage(),
        BusinessProfilePage(),
      ];
    }
  }

  List<NavigationDestination> _getDestinations() {
    final role = user?['role'] ?? 'user';
    if (role == 'owner' || role == 'staff') {
      return [
        NavigationDestination(
          icon: Icon(Icons.restaurant_menu),
          selectedIcon: Icon(
            Icons.restaurant_menu,
            color: AppColor.businessMain,
          ),
          label: "Products",
        ),
        NavigationDestination(
          icon: Icon(Icons.sell),
          selectedIcon: Icon(Icons.sell, color: AppColor.businessMain),
          label: "Categories",
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long),
          selectedIcon: Icon(Icons.receipt_long, color: AppColor.businessMain),
          label: "Orders",
        ),
        NavigationDestination(
          icon: Icon(Icons.store),
          selectedIcon: Icon(Icons.store, color: AppColor.businessMain),
          label: "Restaurant",
        ),
        NavigationDestination(
          icon: Icon(Icons.person),
          selectedIcon: Icon(Icons.person, color: AppColor.businessMain),
          label: "Profile",
        ),
      ];
    } else {
      return [
        NavigationDestination(
          icon: Icon(Icons.store),
          selectedIcon: Icon(Icons.store, color: AppColor.businessMain),
          label: "Restaurants",
        ),
        NavigationDestination(
          icon: Icon(Icons.search),
          selectedIcon: Icon(Icons.search, color: AppColor.businessMain),
          label: "Search",
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment),
          selectedIcon: Icon(Icons.assignment, color: AppColor.businessMain),
          label: "Applications",
        ),
        NavigationDestination(
          icon: Icon(Icons.person),
          selectedIcon: Icon(Icons.person, color: AppColor.businessMain),
          label: "Profile",
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = _getPages();
    final destinations = _getDestinations();
    final role = user!['role'];

    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          ModeService.logoAsset,
          width: 110,
          height: 40,
          fit: BoxFit.cover,
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                currentPageIndex = pages.length - 1;
              });
            },
            icon: Icon(Icons.person),
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.all(12),
        child: pages[currentPageIndex],
      ),
      floatingActionButton: _buildFAB(role, currentPageIndex),
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        indicatorColor: Colors.transparent,
        onDestinationSelected: (int index) {
          setState(() => currentPageIndex = index);
        },
        selectedIndex: currentPageIndex,
        destinations: destinations,
      ),
    );
  }

  Widget? _buildFAB(String role, int pageIndex) {
    if ((role == 'owner' || role == 'staff') && pageIndex == 0) {
      return FloatingActionButton(
        onPressed: () => openProductForm(context, user!['restaurantId']),
        backgroundColor: AppColor.businessMain,
        child: const Icon(Icons.add, color: Colors.white),
      );
    }

    if ((role == 'owner' || role == 'staff') && pageIndex == 1) {
      return FloatingActionButton(
        onPressed: () => openCategoryForm(context, user!['restaurantId']),
        backgroundColor: AppColor.businessMain,
        child: const Icon(Icons.add, color: Colors.white),
      );
    }

    if (role == 'user' && (pageIndex == 0 || pageIndex == 1)) {
      return FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BusinessResFormPage()),
          );
          if (created == true) _loadUser();
        },
        backgroundColor: AppColor.businessMain,
        icon: const Icon(Icons.add_business, color: Colors.white),
        label: const Text(
          "Open Restaurant",
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    return null;
  }
}
