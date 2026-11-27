import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import 'PosterEditor.dart';
import 'PosterSelectPage.dart';

class BusinessPage extends StatefulWidget {
  const BusinessPage({super.key});

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  int selectedCategory = 0;

  /// SAFE IMAGE
  String safeImage(dynamic img) {
    if (img == null || img.toString().isEmpty) {
      return "https://picsum.photos/300/400?random=${DateTime.now().millisecondsSinceEpoch}";
    }
    return img.toString();
  }

  /// SAFE TEXT
  String safeText(dynamic txt) {
    if (txt == null) return "";
    return txt.toString();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CategoryProvider>(context);

    /// LOADING
    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    /// NO DATA
    if (provider.categories.isEmpty) {
      return const Scaffold(body: Center(child: Text("No Data")));
    }

    final categories = provider.categories;

    /// SAFE INDEX
    if (selectedCategory >= categories.length) {
      selectedCategory = 0;
    }

    var posters = categories[selectedCategory]["sub_categories"];

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("BUSINESS", style: TextStyle(color: Colors.orange)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// CATEGORY BAR
            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    safeText(categories[selectedCategory]["name"]),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => showCategoryDialog(categories),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Change Category",
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// TOP IMAGE POST
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "Top Image Post",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: posters.length,
                itemBuilder: (context, index) {
                  var poster = posters[index];
                  String image = safeImage(poster["image"]);

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PosterEditor(image: image),
                        ),
                      );
                    },
                    child: Container(
                      width: 120,
                      margin: const EdgeInsets.only(left: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            /// CATEGORY WISE CONTENT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Category Wise Content",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PosterSelectPage(
                            title: safeText(
                              categories[selectedCategory]["name"],
                            ),
                            posters: posters,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(
                            safeImage(posters[0]["image"]),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${safeText(categories[selectedCategory]["name"])}\nImages",
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// GENERAL IMAGES
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "General Images",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),

            const SizedBox(height: 10),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: posters.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                var poster = posters[index];
                String image = safeImage(poster["image"]);
                String name = safeText(poster["name"]);

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PosterEditor(image: image),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        height: 70,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: NetworkImage(image),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// CATEGORY CHANGE DIALOG
  void showCategoryDialog(List categories) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(safeText(categories[index]["name"])),
              onTap: () {
                setState(() {
                  selectedCategory = index;
                });
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }
}
