import 'package:flutter/material.dart';

class WebProfilePage extends StatelessWidget {
  const WebProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Web Profile"), centerTitle: true),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER IMAGE
            Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    "https://images.unsplash.com/photo-1498050108023-c5249f4df085",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// LOGO
            const CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage(
                "https://apiengine.kingtechnology.in/brandbaba/categories/logo.png",
              ),
            ),

            const SizedBox(height: 10),

            /// BUSINESS NAME
            const Text(
              "King Technology",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            const Text(
              "Digital Marketing & Design Services",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            /// ABOUT
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "We provide professional design services like logo design, poster creation, festival frames and digital marketing solutions.",
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 25),

            /// CONTACT BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                contactButton(Icons.call, "Call"),
                contactButton(Icons.email, "Email"),
                contactButton(Icons.language, "Website"),
              ],
            ),

            const SizedBox(height: 30),

            /// SERVICES SECTION
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Our Services",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 15),

            serviceCard("Logo Design"),
            serviceCard("Poster Maker"),
            serviceCard("Festival Frame"),
            serviceCard("Digital Marketing"),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// CONTACT BUTTON
  static Widget contactButton(IconData icon, String title) {
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.orange.shade100,
          child: Icon(icon, color: Colors.orange),
        ),
        const SizedBox(height: 5),
        Text(title),
      ],
    );
  }

  /// SERVICE CARD
  static Widget serviceCard(String title) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)],
      ),

      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.orange),
          const SizedBox(width: 10),
          Text(title),
        ],
      ),
    );
  }
}
