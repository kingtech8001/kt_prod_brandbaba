import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../screens/BottomNavigation.dart';
import '../utils/snackbar_helper.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;

  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController confirmPassword = TextEditingController();

  bool hidePassword = true;

  void showMessage(String msg, {bool isError = false}) {
    if (isError) {
      SnackBarHelper.error(context, msg);
    } else {
      SnackBarHelper.success(context, msg);
    }
  }

  /// LOGIN
  void login() async {
    var res = await AuthService.login(email.text, password.text);

    if (res["token"] != null) {
      showMessage("Login Success", isError: false);

      final prefs = await SharedPreferences.getInstance();

      /// 🔥 IMPORTANT (ADD THIS)
      await prefs.setString("token", res["token"]);

      await prefs.setString("email", email.text);
      await prefs.setString(
        "name",
        res["user"]?["name"] ?? email.text.split("@")[0],
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Bottomnavbar()),
      );
    } else {
      showMessage(res["message"] ?? "Login Failed", isError: true);
    }
  }

  /// REGISTER
  void register() async {
    if (name.text.isEmpty) {
      showMessage("Enter Name", isError: true);
      return;
    }

    if (password.text != confirmPassword.text) {
      showMessage("Passwords do not match", isError: true);
      return;
    }

    var res = await AuthService.register(name.text, email.text, password.text);

    if (res["success"] == true) {
      showMessage("Register Success 🎉", isError: false);
      setState(() => isLogin = true);
    } else {
      showMessage(res["message"] ?? "Register Failed", isError: true);
    }
  }

  void openForgotDialog() {
    showDialog(
      context: context,
      builder: (context) => const ForgotPasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange, Colors.deepOrange],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: const Center(
                child: Text(
                  "BrandBaba",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// TOGGLE
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                toggleButton("Login", true),
                toggleButton("Register", false),
              ],
            ),

            const SizedBox(height: 20),

            /// CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(blurRadius: 10, color: Colors.grey.shade300),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isLogin ? "Login" : "Register",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// NAME (REGISTER ONLY)
                  if (!isLogin) ...[
                    TextField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: "Name",
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.orange,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],

                  /// EMAIL
                  TextField(
                    controller: email,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.orange,
                          width: 2,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// PASSWORD
                  TextField(
                    controller: password,
                    obscureText: hidePassword,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => hidePassword = !hidePassword);
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.orange,
                          width: 2,
                        ),
                      ),
                    ),
                  ),

                  /// CONFIRM PASSWORD
                  if (!isLogin) ...[
                    const SizedBox(height: 15),
                    TextField(
                      controller: confirmPassword,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Confirm Password",
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.orange,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  if (isLogin)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: openForgotDialog,
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  /// BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLogin ? login : register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(isLogin ? "Login" : "Register"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// TOGGLE BUTTON
  Widget toggleButton(String text, bool value) {
    bool active = isLogin == value;

    return GestureDetector(
      onTap: () => setState(() => isLogin = value),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.orange : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20), // ✅ FIXED
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  TextEditingController emailController = TextEditingController();
  TextEditingController otpController = TextEditingController();
  TextEditingController newPassController = TextEditingController();

  bool otpSent = false;
  bool loading = false;

  void showMessage(String msg, {bool isError = false}) {
    if (isError) {
      SnackBarHelper.error(context, msg);
    } else {
      SnackBarHelper.success(context, msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Reset Password",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              /// EMAIL
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// OTP + NEW PASSWORD (ONLY AFTER OTP)
              if (otpSent) ...[
                TextField(
                  controller: otpController,
                  decoration: InputDecoration(
                    labelText: "OTP",
                    prefixIcon: const Icon(Icons.verified),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: newPassController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "New Password",
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              /// BUTTON / LOADING
              loading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          /// STEP 1: SEND OTP
                          if (!otpSent) {
                            if (emailController.text.isEmpty) {
                              showMessage("Enter Email", isError: true);
                              return;
                            }

                            setState(() => loading = true);

                            var res = await AuthService.forgotPassword(
                              emailController.text,
                            );

                            setState(() => loading = false);

                            print(res); // 🔥 DEBUG

                            /// ✅ FLEXIBLE CONDITION (IMPORTANT FIX)
                            if (res["success"] == true ||
                                (res["message"] != null &&
                                    res["message"]
                                        .toString()
                                        .toLowerCase()
                                        .contains("otp"))) {
                              setState(() => otpSent = true);
                              showMessage("OTP Sent ✅", isError: false);
                            } else {
                              showMessage(
                                res["message"] ?? "Failed to send OTP",
                                isError: true,
                              );
                            }
                          }
                          /// STEP 2: VERIFY OTP + RESET PASSWORD
                          else {
                            if (otpController.text.isEmpty ||
                                newPassController.text.isEmpty) {
                              showMessage("Fill all fields", isError: true);
                              return;
                            }

                            setState(() => loading = true);

                            var res = await AuthService.verifyOtpReset(
                              emailController.text,
                              otpController.text,
                              newPassController.text,
                            );

                            setState(() => loading = false);

                            print(res); // 🔥 DEBUG

                            if (res["success"] == true ||
                                (res["message"] != null &&
                                    res["message"]
                                        .toString()
                                        .toLowerCase()
                                        .contains("password"))) {
                              Navigator.pop(context);
                              showMessage(
                                "Password Changed 🔥",
                                isError: false,
                              );
                            } else {
                              showMessage(
                                res["message"] ?? "Failed to reset password",
                                isError: true,
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(!otpSent ? "Send OTP" : "Change Password"),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
