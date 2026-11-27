import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CategoryProvider extends ChangeNotifier {
  List categories = [];
  List holidays = [];

  bool isLoading = false;
  bool isCalendarLoading = false;

  /// 🔥 CATEGORY API
  Future<void> fetchCategories() async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse(
          "https://us-central1-pdf-merge-a77ae.cloudfunctions.net/api/categories",
        ),
      );

      print("CATEGORY STATUS: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        categories = data["categories"];
      } else {
        print("Category API Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Category Error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  /// 🔥 CALENDAR API
  Future<void> fetchHolidays() async {
    try {
      isCalendarLoading = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse(
          "https://us-central1-pdf-merge-a77ae.cloudfunctions.net/api/calendar/holidays",
        ),
      );

      print("CALENDAR STATUS: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        holidays = data["holidays"];
      } else {
        print("Calendar API Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Calendar Error: $e");
    }

    isCalendarLoading = false;
    notifyListeners();
  }
}
