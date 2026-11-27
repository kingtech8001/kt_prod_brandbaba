import 'package:flutter/material.dart';

class Frame15 extends StatelessWidget {
  final List<bool>? showIcons;

  const Frame15({super.key, this.showIcons});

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
              style: const TextStyle(color: Colors.white, fontSize: 11),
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
    if (show(3)) contacts.add(contactItem(Icons.language, "kingtechnology.in"));
    if (show(5)) contacts.add(contactItem(Icons.location_on, "Rajkot"));

    return Stack(
      children: [
        /// TOP BRAND
        Positioned(
          top: 25,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(.15), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                if (show(0))
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.business, color: Colors.white),
                  ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Text(
                    "King Technology",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),

                if (show(4)) const Icon(Icons.badge, color: Colors.blue),
              ],
            ),
          ),
        ),

        /// WAVE DESIGN
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: 180,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff667eea), Color(0xff764ba2)],
                ),
              ),
            ),
          ),
        ),

        /// CONTACT PANEL
        if (contacts.isNotEmpty)
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: contacts),
            ),
          ),

        /// BORDER
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.deepPurple, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 40,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
