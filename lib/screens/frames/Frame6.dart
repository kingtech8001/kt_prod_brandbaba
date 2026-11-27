import 'package:flutter/material.dart';

class Frame6 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame6({super.key, this.showIcons});

  bool show(int index) {
    if (showIcons == null) return true;
    if (index >= showIcons!.length) return true;
    return showIcons![index];
  }

  Widget contactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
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
        /// DIAGONAL SHAPE
        Positioned(
          top: 0,
          left: 0,
          child: ClipPath(
            clipper: DiagonalClipper(),
            child: Container(
              width: 220,
              height: 180,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff2193b0), Color(0xff6dd5ed)],
                ),
              ),
            ),
          ),
        ),

        /// BRAND CARD
        Positioned(
          top: 40,
          left: 30,
          right: 30,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(.2), blurRadius: 10),
              ],
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blue,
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

                if (show(4)) const Icon(Icons.badge, color: Colors.blue),
              ],
            ),
          ),
        ),

        /// CONTACT PANEL
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 20,
            left: 30,
            right: 30,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff2193b0), Color(0xff6dd5ed)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: contacts,
              ),
            ),
          ),

        /// BOTTOM ACCENT
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff2193b0), Color(0xff6dd5ed)],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),

        /// BORDER
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// DIAGONAL CLIPPER
class DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, size.height);
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
