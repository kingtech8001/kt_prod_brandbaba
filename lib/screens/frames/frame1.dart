import 'package:flutter/material.dart';

class Frame1 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame1({super.key, this.showIcons});

  bool show(int index) {
    if (showIcons == null) return true;
    if (index >= showIcons!.length) return true;
    return showIcons![index];
  }

  Widget contactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> contacts = [];

    if (show(1)) contacts.add(contactItem(Icons.email, "kingtech@gmail.com"));
    if (show(2)) contacts.add(contactItem(Icons.phone, "+91 9876543210"));
    if (show(3)) contacts.add(contactItem(Icons.language, "kingtech.com"));
    if (show(5)) contacts.add(contactItem(Icons.location_on, "Rajkot"));

    return Stack(
      children: [
        /// HEADER
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.deepOrange],
              ),
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.business, color: Colors.black),
                  ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    "King Technology",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),

                if (show(4))
                  const Icon(Icons.badge, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),

        /// GLASS FOOTER
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: contacts),
            ),
          ),
      ],
    );
  }
}
