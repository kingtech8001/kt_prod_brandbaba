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
    return imagePosters[index]["image"];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PosterEditor(image: getImage(selectedIndex)),
                  ),
                );
              },
              child: const Text("NEXT"),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          /// PREVIEW
          Container(
            height: 250,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                image: NetworkImage(getImage(selectedIndex)),
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// POSTERS GRID
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),

              itemCount: imagePosters.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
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
                            color: Colors.orange.withOpacity(.6),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Center(
                            child: Icon(Icons.check, color: Colors.white),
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
