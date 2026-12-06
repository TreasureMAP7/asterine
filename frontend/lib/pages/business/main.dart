import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/business/category.dart';
import 'package:frontend/pages/business/order.dart';
import 'package:frontend/pages/business/product.dart';
import 'package:frontend/pages/business/profile.dart';
import 'package:frontend/pages/business/restaurant.dart';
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
  List<Widget> get pages => [
    BusinessProductPage(),
    BusinessCategoryPage(),
    BusinessRestaurantPage(),
    BusinessOrderPage(),
    BusinessProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final result = await AuthService.getUserFromToken();

    if (!mounted) return;

    setState(() {
      user = result;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                currentPageIndex = 0;
              });
            },
            icon: Icon(Icons.restaurant_menu),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                currentPageIndex = 4;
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await AuthService.logout();

          if (!context.mounted) return;

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const WelcomePage()),
            (route) => false,
          );
        },
        shape: CircleBorder(),
        child: Icon(Icons.logout),
      ),
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        indicatorColor: Colors.transparent,
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        selectedIndex: currentPageIndex,
        destinations: [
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
            icon: Icon(Icons.store),
            selectedIcon: Icon(Icons.store, color: AppColor.businessMain),
            label: "Restaurant",
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            selectedIcon: Icon(
              Icons.receipt_long,
              color: AppColor.businessMain,
            ),
            label: "Orders",
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            selectedIcon: Icon(Icons.person, color: AppColor.businessMain),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Preview Page', size: Size(400, 650))
Widget mySampleText() {
  return MaterialApp(theme: AppTheme.business, home: BusinessMainPage());
}
