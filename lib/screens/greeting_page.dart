import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../providers/category_provider.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadJson();
    });
  }

  Future<void> loadJson() async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);

    List allPosters = [];

    if (provider.categories.isNotEmpty) {
      for (var category in provider.categories) {
        if (category["sub_categories"] != null) {
          allPosters.addAll(category["sub_categories"]);
        }
      }
    }

    if (allPosters.isEmpty) {
      try {
        final String response = await rootBundle.loadString(
          'assets/json/data.json',
        );
        final data = json.decode(response);
        for (var category in data["categories"]) {
          if (category["sub_categories"] != null) {
            allPosters.addAll(category["sub_categories"]);
          }
        }
      } catch (e) {
        print("Error loading fallback data.json: $e");
      }
    }

    if (mounted) {
      setState(() {
        posters = allPosters;
        filtered = posters;
      });
    }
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
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    try {
      final file = await DefaultCacheManager().getSingleFile(widget.url);
      if (!mounted) return;

      controller = VideoPlayerController.file(File(file.path));
      await controller!.initialize();
      if (mounted) {
        controller!.pause();
        setState(() {});
      }
    } catch (e) {
      print("Video thumbnail init error: $e");
      try {
        if (!mounted) return;
        controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.url),
          httpHeaders: const {
            'User-Agent':
                'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1',
          },
        );
        await controller!.initialize();
        if (mounted) {
          controller!.pause();
          setState(() {});
        }
      } catch (fallbackErr) {
        print("Video thumbnail fallback error: $fallbackErr");
      }
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.play_circle_fill, color: Colors.orange, size: 36),
        ),
      );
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
