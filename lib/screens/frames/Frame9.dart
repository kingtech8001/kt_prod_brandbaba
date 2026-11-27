import 'package:flutter/material.dart';

class Frame9 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame9({super.key, this.showIcons});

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
        /// TOP GRADIENT
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 140,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff8E2DE2), Color(0xff4A00E0)],
              ),
            ),
          ),
        ),

        /// BRAND CARD
        Positioned(
          top: 60,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(.2), blurRadius: 10),
              ],
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.deepPurple,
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

                if (show(4)) const Icon(Icons.badge, color: Colors.deepPurple),
              ],
            ),
          ),
        ),

        /// CONTACT STRIP
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff8E2DE2), Color(0xff4A00E0)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.center,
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
                border: Border.all(color: Colors.deepPurple, width: 4),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
