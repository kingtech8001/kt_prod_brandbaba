import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Terms & Conditions")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Terms & Conditions",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 15),

            Text(
              "Welcome to BrandBaba App. By using this application you agree to the following terms and conditions.",
              style: TextStyle(fontSize: 14),
            ),

            SizedBox(height: 15),

            Text(
              "1. Use of Application",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "Users may use this app to create posters, images, and promotional content. Misuse of the application is strictly prohibited.",
            ),

            SizedBox(height: 10),

            Text(
              "2. User Content",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "Users are responsible for the content they create using the app. We are not responsible for misuse or illegal content.",
            ),

            SizedBox(height: 10),

            Text(
              "3. Intellectual Property",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "All templates, designs, and app features belong to BrandBaba and cannot be copied or redistributed without permission.",
            ),

            SizedBox(height: 10),

            Text(
              "4. Limitation of Liability",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(
              "BrandBaba will not be responsible for any damages or losses caused by the use of the application.",
            ),

            SizedBox(height: 10),

            Text("5. Updates", style: TextStyle(fontWeight: FontWeight.bold)),

            Text(
              "We may update or change these terms at any time without prior notice.",
            ),

            SizedBox(height: 20),

            Text("If you have questions please contact us."),
          ],
        ),
      ),
    );
  }
}
