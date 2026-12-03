import 'package:flutter/material.dart';
import 'PosterEditor.dart';

class PosterSelectPage extends StatefulWidget {
  final String title;
  final List posters;

  const PosterSelectPage({
    super.key,
    required this.title,
    required this.posters,
  });

  @override
  State<PosterSelectPage> createState() => _PosterSelectPageState();
}

class _PosterSelectPageState extends State<PosterSelectPage> {
  int selectedIndex = 0;

  /// ONLY IMAGE POSTERS
  late List imagePosters;

  @override
  void initState() {
    super.initState();

    /// FILTER ONLY IMAGE ITEMS
    imagePosters = widget.posters
        .where((poster) => poster["image"] != null)
        .toList();
  }

  /// SAFE IMAGE
  String getImage(int index) {
    if (imagePosters.isEmpty) return "";
    return imagePosters[index]["image"] ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth >= 600;
    final int gridCrossAxisCount = screenWidth >= 900 ? 6 : (isTablet ? 4 : 3);
    final double previewHeight = isTablet ? 320.0 : 250.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                if (imagePosters.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PosterEditor(image: getImage(selectedIndex)),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text("NEXT"),
            ),
          ),
        ],
      ),
      body: imagePosters.isEmpty
          ? const Center(child: Text("No Image Posters Found"))
          : Column(
              children: [
                /// PREVIEW
                Center(
                  child: Container(
                    height: previewHeight,
                    constraints: const BoxConstraints(maxWidth: 600),
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      image: DecorationImage(
                        image: NetworkImage(getImage(selectedIndex)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// POSTERS GRID
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: imagePosters.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCrossAxisCount,
                      crossAxisSpacing: isTablet ? 16 : 10,
                      mainAxisSpacing: isTablet ? 16 : 10,
                    ),
                    itemBuilder: (context, index) {
                      bool isSelected = selectedIndex == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                image: DecorationImage(
                                  image: NetworkImage(getImage(index)),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
