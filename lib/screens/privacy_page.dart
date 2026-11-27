import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Privacy Policy",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 15),

            Text(
              "BrandBaba respects your privacy and is committed to protecting your personal information.",
            ),

            SizedBox(height: 15),

            Text(
              "1. Information We Collect",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "We may collect basic information such as device information, app usage data, and images selected by users for poster creation.",
            ),

            SizedBox(height: 10),

            Text(
              "2. How We Use Information",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "Information is used only to improve app functionality and provide better services.",
            ),

            SizedBox(height: 10),

            Text(
              "3. Data Security",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "We take reasonable measures to protect user data. However, no system is completely secure.",
            ),

            SizedBox(height: 10),

            Text(
              "4. Third-Party Services",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "The app may use third-party services like Google Play Services which may collect information according to their policies.",
            ),

            SizedBox(height: 10),

            Text(
              "5. Changes to Policy",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text("We may update this privacy policy from time to time."),

            SizedBox(height: 20),

            Text("Contact us for any privacy related queries."),
          ],
        ),
      ),
    );
  }
}
