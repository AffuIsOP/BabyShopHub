import 'package:babyshophub/pages/HomePage.dart';
import 'package:babyshophub/pages/OrderPage.dart';
import 'package:babyshophub/pages/ProfilePage.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

class BottomNav extends StatefulWidget {
  final String userEmail;

  const BottomNav({super.key, required this.userEmail});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late HomePage homepage;
  late Orderdetail order;
  late ProfilePage profile;
  late List<Widget> pages;
  int currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    homepage = HomePage(userEmail: widget.userEmail);
    order = Orderdetail(userEmail: widget.userEmail);
    profile = ProfilePage(userEmail: widget.userEmail);
    pages = [homepage, order, profile];
  }

  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CurvedNavigationBar(
        height: 65,
        backgroundColor: Colors.transparent,
        color: Colors.black,
        animationDuration: Duration(milliseconds: 500),
        onTap: (int index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        items: [
          Icon(Icons.home_outlined, color: Colors.white),
          Icon(Icons.shopping_bag_outlined, color: Colors.white),
          Icon(Icons.person_outlined, color: Colors.white),
        ],
      ),
      body: pages[currentTabIndex],
    );
  }
}
