import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'providers/category_provider.dart';
import 'providers/editor_provider.dart';

import 'services/auth_page.dart';
import 'screens/BottomNavigation.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
    String? token = prefs.getString("token");

    if (email != null &&
        email.isNotEmpty &&
        token != null &&
        token.isNotEmpty) {
      startPage = const Bottomnavbar();
    } else {
      startPage = const AuthPage();
    }

    if (mounted) {
      setState(() {});
    }

    _askPermissionsOnce();
  }

  /// Asks for media permissions the first time the app is opened.
  /// An explanation dialog comes first, then the system prompts.
  Future<void> _askPermissionsOnce() async {
    if (kIsWeb) return;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('permissions_asked') ?? false) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctx = navigatorKey.currentContext;
      if (ctx == null || !mounted) return;

      await showDialog(
        context: ctx,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Allow access'),
          content: const Text(
            'Brand Baba needs access to your photos and videos so you can '
            'choose logos and backgrounds and save your finished posters '
            'to your gallery.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (Platform.isIOS) {
        await Permission.photos.request();
      } else if (Platform.isAndroid) {
        await Permission.photos.request(); // Android 13+
        await Permission.videos.request(); // Android 13+
        await Permission.storage.request(); // Android 12 and below
      }

      await prefs.setBool('permissions_asked', true);
    });
  }

  @override
  Widget build(BuildContext context) {
    /// 🔥 LOADING SCREEN (IMPORTANT)
    if (startPage == null) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator(color: Colors.orange)),
        ),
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
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.orange,
            primary: Colors.orange,
            secondary: Colors.deepOrange,
          ),
          primaryColor: Colors.orange,
          dialogTheme: DialogThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.orange),
          ),
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: Colors.orange,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 2),
            ),
          ),
          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: Colors.orange,
            selectionColor: Colors.orangeAccent,
            selectionHandleColor: Colors.orange,
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.all(Colors.orange),
          ),
          tabBarTheme: const TabBarThemeData(
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            unselectedLabelColor: Colors.grey,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),
        ),
        home: startPage,
      ),
    );
  }
}
