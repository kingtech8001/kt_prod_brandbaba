import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import 'PosterEditor.dart';
import 'PosterSelectPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime selectedDate = DateTime.now();

  /// DATE CHECK
  bool isSameDate(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  /// CURRENT WEEK
  List<DateTime> getCurrentWeek() {
    DateTime now = DateTime.now();
    return List.generate(7, (index) => now.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CategoryProvider>(context);

    /// LOADING
    if (provider.isLoading || provider.isCalendarLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    /// NO DATA
    if (provider.categories.isEmpty) {
      return const Scaffold(body: Center(child: Text("No Data From API")));
    }

    final categories = provider.categories;
    final holidays = provider.holidays;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header(),
              banner(),

              title("Festival Calendar"),
              calendarUI(),

              const SizedBox(height: 10),
              festivalBox(holidays),

              /// 🔥 ALL CATEGORIES
              buildCategorySection(categories),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  /// CATEGORY UI
  Widget buildCategorySection(List categories) {
    return Column(
      children: List.generate(categories.length, (index) {
        var category = categories[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title(category["name"]),
            index == 0
                ? servicesUI(category["sub_categories"])
                : postersUI(category["sub_categories"], category["name"]),
          ],
        );
      }),
    );
  }

  /// HEADER
  Widget header() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text("King Technology"),
          ),
          const Text(
            "BrandBaba",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const Row(
            children: [
              Icon(Icons.grid_view),
              SizedBox(width: 10),
              Icon(Icons.notifications),
            ],
          ),
        ],
      ),
    );
  }

  /// BANNER
  Widget banner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [Colors.orange, Colors.deepOrange],
        ),
      ),
      child: const Center(
        child: Text(
          "Lifetime Brandbaba Offer\n₹997",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// TITLE
  Widget title(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// CALENDAR
  Widget calendarUI() {
    List<DateTime> week = getCurrentWeek();
    List days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: week.length,
        itemBuilder: (context, index) {
          DateTime day = week[index];

          bool selected = isSameDate(selectedDate, day);
          bool today = isSameDate(DateTime.now(), day);

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDate = day;
              });
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.orange
                    : today
                    ? Colors.orange.shade200
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(days[day.weekday % 7]),
                  const SizedBox(height: 5),
                  Text(
                    day.day.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// FESTIVAL (API)
  Widget festivalBox(List holidays) {
    List todaysFestivals = holidays.where((h) {
      DateTime d = DateTime.parse(h["date"]);
      return isSameDate(d, selectedDate);
    }).toList();

    if (todaysFestivals.isEmpty) {
      return Container(
        height: 150,
        margin: const EdgeInsets.all(15),
        alignment: Alignment.center,
        child: const Text("No Festival"),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: todaysFestivals.length,
        itemBuilder: (context, index) {
          var festival = todaysFestivals[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PosterEditor(image: festival["image"]),
                ),
              );
            },
            child: Container(
              width: 250,
              margin: const EdgeInsets.only(left: 15),
              child: Image.network(festival["image"], fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  /// SERVICES
  Widget servicesUI(List services) {
    double screenWidth = MediaQuery.of(context).size.width;

    int crossAxisCount = screenWidth < 400
        ? 3
        : screenWidth < 700
        ? 4
        : 6;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: services.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          var service = services[index];

          return Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                      image: NetworkImage(service["image"]),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                service["name"],
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  /// POSTERS
  Widget postersUI(List posters, String titleName) {
    var filtered = posters.where((p) => p["image"] != null).toList();

    double screenWidth = MediaQuery.of(context).size.width;
    double itemWidth = screenWidth * 0.3;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: SizedBox(
        height: itemWidth * 1.4,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            var poster = filtered[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PosterSelectPage(title: titleName, posters: filtered),
                  ),
                );
              },
              child: Container(
                width: itemWidth,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(poster["image"]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
