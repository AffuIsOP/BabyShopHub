import 'package:babyshophub/pages/Admin/AdminProfile.dart';
import 'package:babyshophub/pages/Admin/HomeAdmin.dart';
import 'package:babyshophub/pages/Admin/ShowOrders.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

class AdminBottomNav extends StatefulWidget {
    final String userEmail;

  const AdminBottomNav({super.key, required this.userEmail});

  @override
  State<AdminBottomNav> createState() => _AdminBottomNavState();
}

class _AdminBottomNavState extends State<AdminBottomNav> {
  late HomeAdmin adminhome;
  late ShowOrders orders;
  late AdminProfile profile;
  late List<Widget> pages;
  int currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    adminhome = HomeAdmin();
    orders = ShowOrders();
    profile = AdminProfile(userEmail: widget.userEmail);
    pages = [adminhome, orders, profile];
  }

  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CurvedNavigationBar(
        height: 65,
        backgroundColor: Colors.white,
        color: Colors.black,
        animationDuration: Duration(milliseconds: 500),
        onTap: (int index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        items: [
          Icon(Icons.menu_outlined, color: Colors.white),
          Icon(Icons.shopping_bag_outlined, color: Colors.white),
          Icon(Icons.person_outlined, color: Colors.white),
        ],
      ),
      body: pages[currentTabIndex],
    );
  }
}
