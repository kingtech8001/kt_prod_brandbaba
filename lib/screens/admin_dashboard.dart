import 'package:flutter/material.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Widget statCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white)),

              const SizedBox(height: 5),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          Icon(icon, color: Colors.white, size: 30),
        ],
      ),
    );
  }

  Widget menuCard(String title, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.orange.shade100,
            child: Icon(icon, color: Colors.orange),
          ),

          const SizedBox(height: 10),

          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Admin Panel"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            /// STAT CARDS
            Row(
              children: [
                Expanded(
                  child: statCard("Posters", "245", Colors.orange, Icons.image),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: statCard("Users", "120", Colors.blue, Icons.people),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: statCard(
                    "Frames",
                    "35",
                    Colors.green,
                    Icons.filter_frames,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: statCard(
                    "Festivals",
                    "18",
                    Colors.purple,
                    Icons.event,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// MENU GRID
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,

                children: [
                  menuCard("Posters", Icons.image),
                  menuCard("Categories", Icons.category),
                  menuCard("Frames", Icons.filter_frames),
                  menuCard("Festivals", Icons.event),
                  menuCard("Users", Icons.people),
                  menuCard("Settings", Icons.settings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
