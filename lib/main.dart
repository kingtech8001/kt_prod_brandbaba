import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'providers/category_provider.dart';
import 'providers/editor_provider.dart';

import 'services/auth_page.dart';
import 'screens/BottomNavigation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget? startPage;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? email = prefs.getString("email");

    if (email != null && email.isNotEmpty) {
      startPage = const Bottomnavbar();
    } else {
      startPage = const AuthPage();
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    /// 🔥 LOADING SCREEN (IMPORTANT)
    if (startPage == null) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EditorProvider()),
        ChangeNotifierProvider(
          create: (_) => CategoryProvider()
            ..fetchCategories()
            ..fetchHolidays(),
        ),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, home: startPage),
    );
  }
}
