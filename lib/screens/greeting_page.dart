import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'PosterEditor.dart';

class GreetingPage extends StatefulWidget {
  const GreetingPage({super.key});

  @override
  State<GreetingPage> createState() => _GreetingPageState();
}

class _GreetingPageState extends State<GreetingPage> {
  List posters = [];
  List filtered = [];

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    final String response = await rootBundle.loadString(
      'assets/json/data.json',
    );

    final data = json.decode(response);

    List allPosters = [];

    for (var category in data["categories"]) {
      allPosters.addAll(category["sub_categories"]);
    }

    setState(() {
      posters = allPosters;
      filtered = posters;
    });
  }

  void search(String value) {
    String query = value.trim().toLowerCase();

    if (query.isEmpty) {
      setState(() {
        filtered = posters;
      });
      return;
    }

    setState(() {
      filtered = posters.where((poster) {
        String name = poster["name"].toLowerCase();
        List words = name.split(" ");

        return name.contains(query) || words.any((w) => w.startsWith(query));
      }).toList();
    });
  }

  void clearSearch() {
    searchController.clear();

    setState(() {
      filtered = posters;
    });
  }

  bool isVideo(Map poster) {
    return poster["video"] != null;
  }

  @override
  Widget build(BuildContext context) {
    if (posters.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Greetings")),
      body: Column(
        children: [
          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: search,
              decoration: InputDecoration(
                hintText: "Search Poster",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          /// NO RESULT
          if (filtered.isEmpty)
            const Expanded(
              child: Center(
                child: Text("No Posters Found", style: TextStyle(fontSize: 18)),
              ),
            )
          else
            /// POSTER GRID
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  var poster = filtered[index];
                  bool videoPoster = isVideo(poster);

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => videoPoster
                              ? PosterEditor(video: poster["video"])
                              : PosterEditor(image: poster["image"]),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.black12,
                      ),
                      child: Stack(
                        children: [
                          /// IMAGE POSTER
                          if (!videoPoster)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.network(
                                poster["image"],
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            )
                          /// VIDEO PREVIEW
                          else
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: VideoThumbnailWidget(url: poster["video"]),
                            ),

                          /// PLAY ICON
                          if (videoPoster)
                            const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 60,
                              ),
                            ),

                          /// NAME
                          Container(
                            alignment: Alignment.bottomLeft,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.6),
                                  Colors.transparent,
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.center,
                              ),
                            ),
                            child: Text(
                              poster["name"],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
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

class VideoThumbnailWidget extends StatefulWidget {
  final String url;

  const VideoThumbnailWidget({super.key, required this.url});

  @override
  State<VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<VideoThumbnailWidget> {
  VideoPlayerController? controller;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        controller!.pause(); // only preview frame
        setState(() {});
      });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Container(color: Colors.grey.shade300);
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller!.value.size.width,
          height: controller!.value.size.height,
          child: VideoPlayer(controller!),
        ),
      ),
    );
  }
}
