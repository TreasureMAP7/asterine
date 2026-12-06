import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/customer/home.dart';
import 'package:frontend/pages/customer/order.dart';
import 'package:frontend/pages/customer/profile.dart';
import 'package:frontend/pages/customer/search.dart';
import 'package:frontend/pages/welcome.dart';
import 'package:frontend/services/auth.dart';
import 'package:frontend/widget/auth_gate.dart';

class CustomerMainPage extends StatefulWidget {
  const new({super.key});

  @override
  State<CustomerMainPage> createState() => _CustomerMainPageState();
}

class _CustomerMainPageState extends State<CustomerMainPage> {
  Map<String, dynamic>? user;

  int currentPageIndex = 0;
  List<Widget> get pages => [
    CustomerHomePage(),
    CustomerSearchPage(),
    CustomerOrderPage(),
    CustomerProfilePage(),
  ];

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
                currentPageIndex = 1;
              });
            },
            icon: Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                currentPageIndex = 3;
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
            icon: Icon(Icons.home),
            selectedIcon: Icon(Icons.home, color: AppColor.customerMain),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search, color: AppColor.customerMain),
            label: "Search",
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            selectedIcon: Icon(
              Icons.receipt_long,
              color: AppColor.customerMain,
            ),
            label: "Orders",
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            selectedIcon: Icon(Icons.person, color: AppColor.customerMain),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Preview Page', size: Size(400, 650))
Widget mySampleText() {
  return MaterialApp(theme: AppTheme.business, home: CustomerMainPage());
}
