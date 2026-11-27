import 'package:flutter/material.dart';

class Frame12 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame12({super.key, this.showIcons});

  bool show(int index) {
    if (showIcons == null) return true;
    if (index >= showIcons!.length) return true;
    return showIcons![index];
  }

  Widget contactItem(IconData icon, String text) {
    return Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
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
        /// LEFT COLOR BAR
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: 16,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xffFF512F), Color(0xffF09819)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        /// TOP BRAND BADGE
        Positioned(
          top: 25,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xffFF512F), Color(0xffF09819)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.business, color: Colors.deepOrange),
                  ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Text(
                    "King Technology",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),

                if (show(4)) const Icon(Icons.badge, color: Colors.white),
              ],
            ),
          ),
        ),

        /// CONTACT BAR
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 0,
            left: 16,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xffFF512F), Color(0xffF09819)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: contacts,
              ),
            ),
          ),

        /// BORDER
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.deepOrange, width: 3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
