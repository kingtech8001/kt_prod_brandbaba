import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../utils/snackbar_helper.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  /// LOAD USER DATA
  void loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    nameController.text = prefs.getString("name") ?? "";
    emailController.text = prefs.getString("email") ?? "";

    setState(() {});
  }

  /// SAVE PROFILE
  void saveProfile() async {
    if (nameController.text.isEmpty) {
      SnackBarHelper.error(context, "Name required");
      return;
    }

    setState(() => loading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", nameController.text);

    await Future.delayed(const Duration(seconds: 1));

    setState(() => loading = false);

    if (!mounted) return;

    SnackBarHelper.success(context, "Profile Updated");

    Navigator.pop(context, true);
  }

  /// 🔥 CHANGE PASSWORD POPUP
  void showChangePasswordDialog() {
    TextEditingController oldPass = TextEditingController();
    TextEditingController newPass = TextEditingController();

    bool dialogLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Change Password"),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: oldPass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Old Password",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: newPass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "New Password",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),

                dialogLoading
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(),
                      )
                    : ElevatedButton(
                        onPressed: () async {
                          if (oldPass.text.isEmpty || newPass.text.isEmpty) {
                            SnackBarHelper.error(
                              this.context,
                              "Fill all fields",
                            );
                            return;
                          }

                          setState(() => dialogLoading = true);

                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          String email = prefs.getString("email") ?? "";

                          var res = await AuthService.changePassword(
                            email,
                            oldPass.text,
                            newPass.text,
                          );

                          print(res); // 🔥 DEBUG

                          setState(() => dialogLoading = false);

                          /// ✅ FIXED CONDITION
                          if (res["success"] == true ||
                              (res["message"] != null &&
                                  res["message"]
                                      .toString()
                                      .toLowerCase()
                                      .contains("password"))) {
                            Navigator.pop(context);

                            SnackBarHelper.success(
                              this.context,
                              "Password Updated",
                            );
                          } else {
                            SnackBarHelper.error(
                              this.context,
                              res["message"] ?? "Something went wrong",
                            );
                          }
                        },
                        child: const Text("Update"),
                      ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            const SizedBox(height: 20),

            /// NAME
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name",
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// EMAIL (READ ONLY)
            TextField(
              controller: emailController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔥 CHANGE PASSWORD OPTION
            GestureDetector(
              onTap: showChangePasswordDialog,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock, color: Colors.black),
                    SizedBox(width: 10),
                    Text(
                      "Change Password",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// SAVE BUTTON
            loading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text("Save Changes"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
