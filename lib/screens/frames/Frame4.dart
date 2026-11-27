import 'package:flutter/material.dart';

class Frame4 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame4({super.key, this.showIcons});

  bool show(int index) {
    if (showIcons == null) return true;
    if (index >= showIcons!.length) return true;
    return showIcons![index];
  }

  Widget contactItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 14),
        const SizedBox(width: 6),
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
        /// LEFT COLOR BLOCK
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: 90,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff11998e), Color(0xff38ef7d)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        /// BRAND CARD
        Positioned(
          top: 30,
          left: 70,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.15),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.business, color: Colors.white),
                  ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    "King Technology",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.black,
                    ),
                  ),
                ),

                if (show(4))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      "KT-01",
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ),

        /// CONTACT BAR
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 25,
            left: 70,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.75),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: contacts),
            ),
          ),

        /// DECORATIVE CIRCLE
        Positioned(
          bottom: -40,
          left: -40,
          child: Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xff11998e), Color(0xff38ef7d)],
              ),
            ),
          ),
        ),

        /// BORDER
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
