import 'package:brand_baba/screens/privacy_page.dart';
import 'package:brand_baba/screens/terms_page.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/auth_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String userName = "User";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  /// LOAD USER NAME
  void loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      userName = prefs.getString("name") ?? "User";
    });
  }

  /// SHARE APP
  void shareApp() {
    Share.share(
      "Download Brand Baba App\nCreate amazing posters easily\n\nhttps://play.google.com/store/apps/details?id=com.brandbaba.app",
    );
  }

  /// LOGOUT
  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  /// DELETE ACCOUNT
  void deleteAccount(String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String email = prefs.getString("email") ?? "";

    var res = await AuthService.deleteAccount(email, password);

    if (!mounted) return;

    /// CHANGE HERE 👇
    if (res["message"] == "User deleted successfully") {
      await prefs.clear();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res["message"] ?? "Something went wrong")),
      );
    }
  }

  /// DELETE CONFIRM DIALOG
  void confirmDelete() {
    TextEditingController passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Account"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Enter your password to delete account"),

              const SizedBox(height: 10),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Password",
                ),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteAccount(passwordController.text);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("PROFILE"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            /// PROFILE CARD
            Container(
              padding: const EdgeInsets.all(15),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xfff59e0b), Color(0xfffb923c)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Row(
                      children: [
                        Icon(
                          Icons.workspace_premium,
                          color: Colors.orange,
                          size: 18,
                        ),
                        SizedBox(width: 5),
                        Text("Premium"),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// BUSINESS / POLITICAL
            Row(
              children: [
                Expanded(
                  child: cardButton(
                    "VIEW BUSINESS",
                    Icons.handshake,
                    Colors.blue.shade200,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: cardButton(
                    "VIEW POLITICAL",
                    Icons.account_balance,
                    Colors.orange.shade100,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// MENU
            menuTile(
              Icons.edit,
              "Edit Profile",
              "Update your name & details",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                );
              },
            ),

            menuTile(
              Icons.share,
              "Share Us",
              "Share Application with your friends & families",
              shareApp,
            ),

            menuTile(
              Icons.description,
              "Terms & Condition",
              "Read & Accept Our Terms & Condition",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TermsPage()),
                );
              },
            ),

            menuTile(
              Icons.privacy_tip,
              "Privacy Policy",
              "Read & Accept Our Privacy Policy",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacyPage()),
                );
              },
            ),

            menuTile(
              Icons.delete_outline_outlined,
              "Delete Your Account",
              "You Delete Your Account Permanent (All Data Removed)",
              confirmDelete,
            ),

            const SizedBox(height: 20),

            /// LOGOUT BUTTON
            Center(
              child: ElevatedButton(
                onPressed: logout,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),

                child: const Text(
                  "Logout",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 5),

            const Center(child: Text("Powered by King Technology")),
          ],
        ),
      ),
    );
  }

  /// CARD BUTTON
  Widget cardButton(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        children: [
          Icon(icon, size: 35),

          const SizedBox(height: 5),

          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// MENU TILE
  Widget menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(10),
              ),

              child: Icon(icon, color: Colors.black),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
