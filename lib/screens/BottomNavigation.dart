import 'package:brand_baba/screens/service_page.dart';
import 'package:flutter/material.dart';
import 'Profile_page.dart';
import 'business_page.dart';
import 'greeting_page.dart';
import 'home_page.dart';

class Bottomnavbar extends StatefulWidget {
  const Bottomnavbar({super.key});

  @override
  State<Bottomnavbar> createState() => _BottomnavbarState();
}

class _BottomnavbarState extends State<Bottomnavbar> {
  int currentIndex = 0;

  final pages = const [
    HomePage(),
    GreetingPage(),
    BusinessPage(),
    ServicePage(),
    ProfilePage(),
  ];

  void changePage(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  Widget navItem(IconData icon, String label, int index) {
    bool active = currentIndex == index;

    return GestureDetector(
      onTap: () => changePage(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: active ? Colors.orange : Colors.grey),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? Colors.orange : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      /// FLOATING BUSINESS BUTTON
      floatingActionButton: Container(
        decoration: BoxDecoration(shape: BoxShape.circle),
        child: FloatingActionButton(
          shape: CircleBorder(),
          backgroundColor: Colors.grey.shade400,
          onPressed: () => changePage(2),
          child: Icon(Icons.business_center, size: 28, color: Colors.black),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      /// BOTTOM BAR
      bottomNavigationBar: BottomAppBar(
        elevation: 15,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              navItem(Icons.home_rounded, "Home", 0),

              navItem(Icons.image_rounded, "Greetings", 1),

              const SizedBox(width: 40),

              navItem(Icons.layers_rounded, "Services", 3),

              navItem(Icons.person_rounded, "Profile", 4),
            ],
          ),
        ),
      ),
    );
  }
}
