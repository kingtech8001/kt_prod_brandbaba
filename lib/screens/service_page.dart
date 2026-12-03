import 'package:flutter/material.dart';
import 'PosterEditor.dart';
import 'ServiceDetailsPage.dart';
import 'WebProfilePage.dart';

class ServicePage extends StatelessWidget {
  const ServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Services",
          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const SizedBox(height: 15),

            /// TOP BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,

              children: [
                /// CUSTOM IMAGE MAKER
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PosterEditor(mode: "image"),
                      ),
                    );
                  },
                  child: topButton(Icons.camera_alt, "Custom Image\nMaker"),
                ),

                /// CUSTOM VIDEO MAKER
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PosterEditor(mode: "video"),
                      ),
                    );
                  },
                  child: topButton(
                    Icons.video_camera_back,
                    "Custom Video\nMaker",
                  ),
                ),

                /// IMAGE TO VIDEO
                GestureDetector(
                  child: topButton(Icons.image, "Create Image\nTo Video"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// WEB PROFILE CARD
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WebProfilePage()),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(blurRadius: 6, color: Colors.grey.shade300),
                  ],
                ),

                child: Row(
                  children: [
                    const Icon(Icons.web, color: Colors.orange),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Web Profile",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Make Your Business Web...",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// OUR SERVICE TITLE
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "Our Service",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 15),

            /// SERVICES LIST
            serviceTile(
              Icons.design_services,
              "Logo Design Services",
              "Logo that matches your brand.....",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailsPage(
                      title: "Logo Design",
                      image:
                          "https://apiengine.kingtechnology.in/brandbaba/categories/logo.png",
                      description:
                          "Make your brand stand out with a professional logo designed to represent your business identity.",
                    ),
                  ),
                );
              },
            ),

            serviceTile(
              Icons.crop,
              "Custom Frame",
              "Business & Political Frame.....",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailsPage(
                      title: "Custom Frame",
                      image:
                          "https://apiengine.kingtechnology.in/brandbaba/categories/business_card.png",
                      description:
                          "Enhance your brand visibility with personalised festival frames including logo, mobile number and brand colors.",
                    ),
                  ),
                );
              },
            ),

            serviceTile(
              Icons.description,
              "Letterhead Design",
              "Create Letterhead Design...",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailsPage(
                      title: "Letterhead Design",
                      image:
                          "https://apiengine.kingtechnology.in/brandbaba/categories/flyer.png",
                      description:
                          "Give your brand a professional identity with custom letterhead designs that reflect your business image.",
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// TOP BUTTON
  static Widget topButton(IconData icon, String title) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,

          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey.shade300)],
          ),

          child: Icon(icon, color: Colors.orange),
        ),

        const SizedBox(height: 8),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  /// SERVICE TILE
  static Widget serviceTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),

          boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey.shade300)],
        ),

        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,

              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),

              child: Icon(icon, color: Colors.orange),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(subtitle, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward, color: Colors.orange),
          ],
        ),
      ),
    );
  }
}
