import 'package:flutter/material.dart';

class Frame10 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame10({super.key, this.showIcons});

  bool show(int index) {
    if (showIcons == null) return true;
    if (index >= showIcons!.length) return true;
    return showIcons![index];
  }

  Widget contactItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> contacts = [];

    if (show(1)) contacts.add(contactItem(Icons.email, "kingtech@gmail.com"));
    if (show(2)) contacts.add(contactItem(Icons.phone, "+91 9876543210"));
    if (show(3)) contacts.add(contactItem(Icons.language, "kingtechnology.in"));
    if (show(5)) contacts.add(contactItem(Icons.location_on, "Rajkot"));

    return Stack(
      children: [
        /// RIGHT RIBBON
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: 70,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xffFF512F), Color(0xffDD2476)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        /// TOP BRAND STRIP
        Positioned(
          top: 20,
          left: 20,
          right: 90,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(.15), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.deepOrange,
                    child: Icon(Icons.business, color: Colors.white),
                  ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Text(
                    "King Technology",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),

                if (show(4)) const Icon(Icons.badge, color: Colors.deepOrange),
              ],
            ),
          ),
        ),

        /// CONTACT CARD
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 20,
            left: 20,
            right: 90,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xffFF512F), Color(0xffDD2476)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(children: contacts),
            ),
          ),

        /// OUTER BORDER
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.deepOrange, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
