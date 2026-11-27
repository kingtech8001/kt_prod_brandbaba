import 'dart:convert';
import 'dart:io';
import 'package:brand_baba/screens/frames/Frame13.dart';
import 'package:brand_baba/screens/frames/Frame14.dart';
import 'package:brand_baba/screens/frames/Frame15.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_box_transform/flutter_box_transform.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../providers/editor_provider.dart';
import 'frames/Frame10.dart';
import 'frames/Frame11.dart';
import 'frames/Frame12.dart';
import 'frames/Frame3.dart';
import 'frames/Frame4.dart';
import 'frames/Frame5.dart';
import 'frames/Frame6.dart';
import 'frames/Frame7.dart';
import 'frames/Frame8.dart';
import 'frames/Frame9.dart';
import 'frames/frame1.dart';
import 'frames/frame2.dart';

class PosterEditor extends StatefulWidget {
  final String? mode;
  final String? image;
  final String? video;

  const PosterEditor({super.key, this.mode, this.image, this.video});

  @override
  State<PosterEditor> createState() => _PosterEditorState();
}

class _PosterEditorState extends State<PosterEditor> {
  ScreenshotController screenshotController = ScreenshotController();
  Uint8List? backgroundBytes;
  // List backgrounds = [];

  VideoPlayerController? _videoController;
  // List frames = [];
  List<bool> showIcons = [true, true, true, true, true, true];
  List<IconData> icons = [
    Icons.add_circle_outline, // logo
    Icons.email, // email
    Icons.phone_android, // phone
    Icons.language, // website
    Icons.badge, // id
    Icons.location_on, // location
  ];
  String? selectedVideoPath;
  List<Widget Function()> frameWidgets = [];

  List socialIcons = [];
  List selectedSocial = [];

  bool showSocialIcons = false;

  String socialPosition = "top_left";

  String socialStyle = "normal";

  /// load Social Icons
  Future<void> loadSocialIcons() async {
    final String response = await rootBundle.loadString(
      'assets/json/social_icons.json',
    );

    final data = json.decode(response);

    context.read<EditorProvider>().setSocialIcons(data["social"]);
  }

  @override
  void initState() {
    super.initState();

    frameWidgets = [
      () => Frame1(showIcons: showIcons),
      () => Frame2(showIcons: showIcons),
      () => Frame3(showIcons: showIcons),
      () => Frame4(showIcons: showIcons),
      () => Frame5(showIcons: showIcons),
      () => Frame6(showIcons: showIcons),
      () => Frame7(showIcons: showIcons),
      () => Frame8(showIcons: showIcons),
      () => Frame9(showIcons: showIcons),
      () => Frame10(showIcons: showIcons),
      () => Frame11(showIcons: showIcons),
      () => Frame12(showIcons: showIcons),
      () => Frame13(showIcons: showIcons),
      () => Frame14(showIcons: showIcons),
      () => Frame15(showIcons: showIcons),
    ];

    Future.microtask(() {
      context.read<EditorProvider>().loadStickers();
      context.read<EditorProvider>().loadEffects();
      context.read<EditorProvider>().loadBackgrounds();
      context.read<EditorProvider>().loadGraphics();
    });
    loadSocialIcons();

    if (widget.video != null && widget.video!.isNotEmpty) {
      _initVideo();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _initVideo() async {
    try {
      if (widget.video == null) return;

      print("Playing video from network: ${widget.video}");

      /// play instantly from network
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(widget.video!),
      );

      await _videoController!.initialize();

      _videoController!.setLooping(true);
      _videoController!.play();

      if (mounted) {
        setState(() {});
      }

      /// download in background for SAVE
      _cacheVideo();
    } catch (e) {
      print("VIDEO INIT ERROR: $e");
    }
  }

  Future<void> _cacheVideo() async {
    try {
      if (widget.video == null) return;

      final file = await DefaultCacheManager().getSingleFile(widget.video!);

      selectedVideoPath = file.path;

      print("Video cached at: $selectedVideoPath");
    } catch (e) {
      print("CACHE ERROR: $e");
    }
  }

  /// SAFE IMAGE LOADER
  Widget loadImage(String path, {BoxFit fit = BoxFit.cover}) {
    if (path.startsWith("http")) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(color: Colors.grey),
      );
    }

    if (kIsWeb) {
      return Image.memory(
        backgroundBytes!,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(color: Colors.grey),
      );
    }

    return Image.file(
      File(path),
      fit: fit,
      errorBuilder: (_, __, ___) => Container(color: Colors.grey),
    );
  }

  /// FONT STYLE
  TextStyle getFontStyle(String font, double size, Color color) {
    switch (font) {
      case "Poppins":
        return GoogleFonts.poppins(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
          height: 1, // important
        );

      case "Montserrat":
        return GoogleFonts.montserrat(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
          height: 1,
        );

      case "Lato":
        return GoogleFonts.lato(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
          height: 1,
        );

      case "Oswald":
        return GoogleFonts.oswald(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
          height: 1,
        );

      default:
        return GoogleFonts.roboto(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
          height: 1,
        );
    }
  }

  /// ADD TEXT
  void addText() async {
    TextEditingController controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Enter Text"),

          content: TextField(controller: controller),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                context.read<EditorProvider>().addText(controller.text);

                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  /// Edit Text
  void editText(int index) async {
    final editor = context.watch<EditorProvider>();
    TextEditingController controller = TextEditingController(
      text: editor.texts[index]["text"],
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Text"),

          content: TextField(controller: controller, autofocus: true),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                editor.updateText(index, controller.text);

                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  /// COLOR
  void changeColor() {
    final editor = context.read<EditorProvider>();

    if (editor.selectedTextIndex == null) return;

    Color pickerColor = editor.texts[editor.selectedTextIndex!]["color"];

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Select Color"),

          content: BlockPicker(
            pickerColor: pickerColor,

            onColorChanged: (color) {
              editor.changeTextColor(color);
            },
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Done"),
            ),
          ],
        );
      },
    );
  }

  /// FONT SIZE + STYLE
  void changeFontSize() {
    final editor = context.read<EditorProvider>();

    if (editor.selectedTextIndex == null) return;

    String fontFamily = editor.texts[editor.selectedTextIndex!]["font"];

    String previewText = editor.texts[editor.selectedTextIndex!]["text"];

    List<String> fonts = ["Roboto", "Poppins", "Montserrat", "Lato", "Oswald"];

    showDialog(
      context: context,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Select Font Style"),

              content: DropdownButton<String>(
                value: fontFamily,
                isExpanded: true,

                items: fonts.map((font) {
                  return DropdownMenuItem(
                    value: font,

                    child: Row(
                      children: [
                        Text(
                          "$font : ",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            previewText,
                            overflow: TextOverflow.ellipsis,
                            style: getFontStyle(font, 18, Colors.black),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                onChanged: (value) {
                  setStateDialog(() {
                    fontFamily = value!;
                  });

                  editor.changeTextFont(value!);
                },
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// ADD IMAGE
  Future<void> addImage() async {
    final picker = ImagePicker();

    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      Uint8List bytes = await file.readAsBytes();

      context.read<EditorProvider>().addImage({
        "path": file.path,
        "bytes": bytes,
        "x": 100.0,
        "y": 100.0,
        "width": 150.0,
        "height": 150.0,
        "flipX": false,
      });
    }
  }

  /// ADD STICKER
  void openStickerPicker() {
    final editor = context.read<EditorProvider>();

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Choose Sticker"),

          content: SizedBox(
            width: 300,
            height: 250,

            child: GridView.builder(
              itemCount: editor.stickers.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),

              itemBuilder: (context, index) {
                final sticker = editor.stickers[index];

                return GestureDetector(
                  onTap: () {
                    editor.addSticker({
                      "image": sticker["image"],
                      "x": 150.0,
                      "y": 150.0,
                      "width": 100.0,
                      "height": 100.0,
                    });

                    Navigator.pop(context);
                  },

                  child: Image.network(sticker["image"]),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// SAVE POSTER
  Future<void> savePoster() async {
    /// VIDEO MODE
    if (_videoController != null) {
      /// wait if video not downloaded yet
      if (selectedVideoPath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Video still downloading... please wait"),
          ),
        );
        return;
      }

      try {
        print("Saving video: $selectedVideoPath");

        final result = await SaverGallery.saveFile(
          file: selectedVideoPath!,
          name: "video_${DateTime.now().millisecondsSinceEpoch}",
          androidRelativePath: "Movies",
          androidExistNotSave: false,
        );

        if (result.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Video saved to gallery")),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Video save failed")));
        }
      } catch (e) {
        print("VIDEO SAVE ERROR: $e");

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Error saving video")));
      }

      return;
    }

    /// IMAGE / POSTER SAVE
    Uint8List? image = await screenshotController.capture();

    if (image == null) return;

    final result = await SaverGallery.saveImage(
      image,
      quality: 100,
      name: "poster_${DateTime.now().millisecondsSinceEpoch}",
      androidExistNotSave: false,
    );

    if (result.isSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Poster saved")));
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      /// Android 13+
      if (await Permission.videos.request().isGranted) {
        return true;
      }

      /// fallback
      if (await Permission.photos.request().isGranted) {
        return true;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Media permission required")),
      );
    }

    return false;
  }

  /// Background Image
  Future<void> pickBackgroundImage() async {
    final picker = ImagePicker();

    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      Uint8List bytes = await file.readAsBytes();

      context.read<EditorProvider>().setBackgroundImage(file.path, bytes);

      /// VIDEO CLEAR (UI side)
      _videoController?.dispose();
      _videoController = null;
    }
  }

  /// PICK VIDEO

  Future<void> pickVideo() async {
    final picker = ImagePicker();

    final file = await picker.pickVideo(source: ImageSource.gallery);

    if (file != null) {
      final editor = context.read<EditorProvider>();

      editor.setVideo(file.path);

      /// VIDEO CONTROLLER (UI SIDE)
      _videoController?.dispose();

      if (kIsWeb) {
        _videoController = VideoPlayerController.networkUrl(
          Uri.parse(file.path),
        );
      } else {
        _videoController = VideoPlayerController.file(File(file.path));
      }

      await _videoController!.initialize();

      _videoController!.play();

      setState(() {}); // ONLY for controller
    }
  }

  /// PICK IMAGE
  Future<void> pickCanvasImage() async {
    final picker = ImagePicker();

    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      Uint8List bytes = await file.readAsBytes();

      context.read<EditorProvider>().setBackgroundImage(file.path, bytes);
    }
  }

  void openBackgroundPicker() {
    final editor = context.read<EditorProvider>();

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Choose Background"),

          content: SizedBox(
            width: 350,
            height: 300,

            child: GridView.builder(
              itemCount: editor.backgrounds.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),

              itemBuilder: (context, index) {
                final bg = editor.backgrounds[index];

                return GestureDetector(
                  onTap: () {
                    context.read<EditorProvider>().selectBackground(
                      bg["image"],
                    );

                    Navigator.pop(context);
                  },

                  child: Image.network(bg["image"], fit: BoxFit.cover),
                );
              },
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<EditorProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black12,
        title: const Text("Poster Editor"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () async {
                bool ok = await requestPermission();
                if (ok) {
                  savePoster();
                }
              },
              icon: const Icon(Icons.download),
              label: const Text("Save"),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              canvas(),

              const SizedBox(height: 10),

              if (editor.activeTool == "Frames") topIcons(),

              const SizedBox(height: 10),

              if (editor.activeTool == "Frames") frameSelector(),

              const SizedBox(height: 10),

              toolbar(),
            ],
          ),

          /// EFFECT PANEL OVERLAY
          if (editor.showEffectsPanel) effectPanel(),
        ],
      ),
    );
  }

  /// CANVAS
  Widget canvas() {
    final editor = context.watch<EditorProvider>();
    return Expanded(
      child: Screenshot(
        controller: screenshotController,
        child: GestureDetector(
          onTap: () {
            context.read<EditorProvider>().clearSelection();
          },
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                /// VIDEO BACKGROUND
                if (_videoController != null &&
                    _videoController!.value.isInitialized)
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _videoController!.value.size.width,
                        height: _videoController!.value.size.height,
                        child: VideoPlayer(_videoController!),
                      ),
                    ),
                  )
                /// SELECT VIDEO BUTTON
                else if (widget.mode == "video")
                  Positioned.fill(
                    child: Center(
                      child: ElevatedButton.icon(
                        onPressed: pickVideo,
                        icon: const Icon(Icons.video_library),
                        label: const Text("Select Video"),
                      ),
                    ),
                  )
                /// SELECT IMAGE BUTTON
                else if (widget.mode == "image")
                  Positioned.fill(
                    child: Center(
                      child: ElevatedButton.icon(
                        onPressed: pickBackgroundImage,
                        icon: const Icon(Icons.image),
                        label: const Text("Select Image"),
                      ),
                    ),
                  ),

                /// IMAGE BACKGROUND
                /// BACKGROUND IMAGE (API / SELECTED)
                if (editor.selectedBackground != null)
                  Positioned.fill(
                    child: Image.network(
                      editor.selectedBackground!,
                      fit: BoxFit.cover,
                    ),
                  )
                /// INITIAL IMAGE (fallback)
                else if (widget.image != null)
                  Positioned.fill(child: loadImage(widget.image!)),

                /// BRIGHTNESS EFFECT
                if (editor.brightness > 0)
                  Positioned.fill(
                    child: Container(
                      color: Colors.white.withOpacity(editor.brightness),
                    ),
                  ),

                /// TEXTURE EFFECT
                if (editor.effectTexture != null)
                  Positioned.fill(
                    child: Opacity(
                      opacity: editor.effectOpacity,
                      child: Image.network(
                        editor.effectTexture!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                /// USER IMAGES
                ...List.generate(editor.images.length, (i) => imageWidget(i)),

                /// TEXTS
                ...List.generate(editor.texts.length, (i) => textWidget(i)),

                /// STICKERS
                ...List.generate(
                  editor.canvasStickers.length,
                  (i) => stickerWidget(i),
                ),

                /// FRAME
                if (editor.selectedFrame >= 0 &&
                    editor.selectedFrame < frameWidgets.length)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: frameWidgets[editor.selectedFrame](),
                    ),
                  ),

                /// SOCIAL ICONS (move after frame)
                if (editor.showSocialIcons && editor.selectedSocial.isNotEmpty)
                  Positioned(
                    top: editor.socialPosition.contains("top") ? 20 : null,
                    bottom: editor.socialPosition.contains("bottom")
                        ? 20
                        : null,
                    left: editor.socialPosition.contains("left") ? 20 : null,
                    right: editor.socialPosition.contains("right") ? 20 : null,

                    child: Row(
                      children: editor.selectedSocial.map((icon) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: editor.socialStyle == "normal"
                                  ? Colors.transparent
                                  : Colors.white,
                              shape: editor.socialStyle == "circle"
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              borderRadius: editor.socialStyle == "round"
                                  ? BorderRadius.circular(10)
                                  : null,
                              border: editor.socialStyle == "round"
                                  ? Border.all(color: Colors.white)
                                  : null,
                            ),
                            child: Image.network(
                              icon["image"],
                              width: 22,
                              height: 22,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// IMAGE
  Widget imageWidget(int index) {
    final editor = context.watch<EditorProvider>();

    var img = editor.images[index];

    bool isSelected = editor.selectedImageIndex == index;

    /// NOT SELECTED
    if (!isSelected) {
      return Positioned(
        left: img["x"],
        top: img["y"],

        child: GestureDetector(
          onTap: () {
            context.read<EditorProvider>().selectImage(index);
          },

          child: SizedBox(
            width: img["width"],
            height: img["height"],

            child: Transform(
              alignment: Alignment.center,

              transform: Matrix4.identity()
                ..scale(img["flipX"] == true ? -1.0 : 1.0, 1.0),

              child: kIsWeb
                  ? Image.memory(img["bytes"], fit: BoxFit.cover)
                  : Image.file(File(img["path"]), fit: BoxFit.cover),
            ),
          ),
        ),
      );
    }

    /// SELECTED
    return Stack(
      clipBehavior: Clip.none,

      children: [
        TransformableBox(
          key: ValueKey("image_$index"),

          rect: Rect.fromLTWH(img["x"], img["y"], img["width"], img["height"]),

          handleAlignment: HandleAlignment.outside,

          onChanged: (result, event) {
            context.read<EditorProvider>().updateImageRect(index, result.rect);
          },

          contentBuilder: (context, rect, flip) {
            return Container(
              width: rect.width,
              height: rect.height,

              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
              ),

              child: Transform(
                alignment: Alignment.center,

                transform: Matrix4.identity()
                  ..scale(img["flipX"] == true ? -1.0 : 1.0, 1.0),

                child: kIsWeb
                    ? Image.memory(img["bytes"], fit: BoxFit.cover)
                    : Image.file(File(img["path"]), fit: BoxFit.cover),
              ),
            );
          },
        ),

        /// FLIP
        Positioned(
          top: img["y"] - 25,
          left: img["x"] - 10,

          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),

            onPressed: () {
              context.read<EditorProvider>().flipImage(index);
            },

            icon: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.blue,
              child: Icon(Icons.flip, size: 14, color: Colors.white),
            ),
          ),
        ),

        /// DELETE
        Positioned(
          top: img["y"] - 25,
          left: img["x"] + img["width"] - 10,

          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),

            onPressed: () {
              context.read<EditorProvider>().deleteImage(index);
            },

            icon: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.red,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  /// TEXT
  Widget textWidget(int index) {
    final editor = context.watch<EditorProvider>();

    var text = editor.texts[index];

    bool isSelected = editor.selectedTextIndex == index;

    /// NOT SELECTED
    if (!isSelected) {
      return Positioned(
        left: text["x"],
        top: text["y"],

        child: GestureDetector(
          onTap: () {
            context.read<EditorProvider>().selectText(index);
          },

          child: Container(
            width: text["width"],
            height: text["height"],
            alignment: Alignment.center,

            child: Text(
              text["text"],
              textAlign: TextAlign.center,
              style: getFontStyle(text["font"], text["size"], text["color"]),
            ),
          ),
        ),
      );
    }

    /// SELECTED
    return Stack(
      clipBehavior: Clip.none,

      children: [
        TransformableBox(
          key: ValueKey("text_$index"),

          rect: Rect.fromLTWH(
            text["x"],
            text["y"],
            text["width"],
            text["height"],
          ),

          onChanged: (result, event) {
            context.read<EditorProvider>().updateTextRect(index, result.rect);
          },

          contentBuilder: (context, rect, flip) {
            return Container(
              width: rect.width,
              height: rect.height,

              alignment: Alignment.center,

              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
              ),

              child: FittedBox(
                fit: BoxFit.contain,

                child: Text(
                  text["text"],
                  textAlign: TextAlign.center,

                  style: getFontStyle(
                    text["font"],
                    text["size"],
                    text["color"],
                  ),
                ),
              ),
            );
          },
        ),

        /// DELETE
        Positioned(
          top: text["y"] - 25,
          left: text["x"] + text["width"] - 10,

          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),

            onPressed: () {
              context.read<EditorProvider>().deleteText(index);
            },

            icon: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.red,

              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),

        /// EDIT
        Positioned(
          top: text["y"] - 25,
          left: text["x"] - 10,

          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),

            onPressed: () {
              editText(index);
            },

            icon: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.blue,

              child: Icon(Icons.edit, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  /// STICKER
  Widget stickerWidget(int index) {
    final editor = context.watch<EditorProvider>();

    var s = editor.canvasStickers[index];

    double width = (s["width"] ?? 100.0).toDouble();
    double height = (s["height"] ?? 100.0).toDouble();
    double x = (s["x"] ?? 0.0).toDouble();
    double y = (s["y"] ?? 0.0).toDouble();

    bool isSelected = editor.selectedStickerIndex == index;

    /// NOT SELECTED
    if (!isSelected) {
      return Positioned(
        left: x,
        top: y,

        child: GestureDetector(
          onTap: () {
            context.read<EditorProvider>().selectSticker(index);
          },

          child: Image.network(
            s["image"],
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    /// SELECTED
    return Stack(
      clipBehavior: Clip.none,

      children: [
        TransformableBox(
          key: ValueKey("sticker_$index"),

          rect: Rect.fromLTWH(x, y, width, height),

          onChanged: (result, event) {
            context.read<EditorProvider>().updateStickerRect(
              index,
              result.rect,
            );
          },

          contentBuilder: (context, rect, flip) {
            return Container(
              width: rect.width,
              height: rect.height,

              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
              ),

              child: Image.network(s["image"], fit: BoxFit.contain),
            );
          },
        ),

        /// DELETE
        Positioned(
          top: y - 25,
          left: x + width - 10,

          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),

            onPressed: () {
              context.read<EditorProvider>().deleteSticker(index);
            },

            icon: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.red,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  /// TOOLBAR
  Widget toolbar() {
    return Container(
      height: 90,
      color: Colors.black,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const SizedBox(width: 10),

            toolButton(Icons.crop, "Frames", frameSelector),
            toolButton(Icons.image, "Image", addImage),
            toolButton(Icons.text_fields, "Text", addText),
            toolButton(Icons.palette, "Color", changeColor),
            toolButton(Icons.font_download, "Font", changeFontSize),
            toolButton(Icons.auto_awesome, "Graphics", openGraphics),
            toolButton(Icons.share, "Social", openSocialSettings),
            toolButton(Icons.auto_fix_high, "Effect", () {
              context.read<EditorProvider>().toggleEffectsPanel();
            }),
            toolButton(Icons.emoji_emotions, "Sticker", openStickerPicker),
            toolButton(Icons.wallpaper, "Background", openBackgroundPicker),

            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }

  /// TOP ICON
  Widget topIcons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(icons.length, (index) {
        return GestureDetector(
          onTap: () {
            context.read<EditorProvider>().toggleFrameIcon(index);
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange),
              borderRadius: BorderRadius.circular(8),
              color: showIcons[index]
                  ? Colors.transparent
                  : Colors.grey.shade300,
            ),
            child: Icon(
              icons[index],
              size: 20,
              color: showIcons[index] ? Colors.orange : Colors.grey,
            ),
          ),
        );
      }),
    );
  }

  ///FRAME SELECTOR
  Widget frameSelector() {
    final editor = context.read<EditorProvider>(); // only here

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: frameWidgets.length,

        itemBuilder: (context, index) {
          bool selected = editor.selectedFrame == index;

          return GestureDetector(
            onTap: () {
              context.read<EditorProvider>().selectFrame(index);
            },

            child: Container(
              width: 90,
              margin: const EdgeInsets.symmetric(horizontal: 8),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? Colors.orange : Colors.grey.shade300,
                  width: 2,
                ),
                color: Colors.white,
              ),

              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: IgnorePointer(
                      child: SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: 400,
                            height: 400,
                            child: frameWidgets[index](),
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (selected)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// TOOL BUTTON
  Widget toolButton(IconData icon, String text, Function onTap) {
    final editor = context.watch<EditorProvider>();
    bool active = editor.activeTool == text;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () {
          context.read<EditorProvider>().setTool(text);
          onTap();
        },
        child: Container(
          width: 60,
          padding: const EdgeInsets.symmetric(vertical: 4), // ↓ reduce height
          decoration: BoxDecoration(
            color: active ? Colors.orange : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // important
            children: [
              Icon(
                icon,
                color: active ? Colors.white : Colors.grey,
                size: 20, // ↓ smaller icon
              ),
              Text(
                text,
                style: TextStyle(
                  color: active ? Colors.white : Colors.grey,
                  fontSize: 10, // ↓ smaller text
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// GRAPHICS
  void openGraphics() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DefaultTabController(
          length: 2,
          child: Container(
            height: 400,
            child: Column(
              children: [
                /// TAB BAR
                const TabBar(
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: "Offer"),
                    Tab(text: "God"),
                  ],
                ),

                /// TAB  VIEW
                Expanded(
                  child: TabBarView(children: [offerGraphics(), godGraphics()]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget offerGraphics() {
    final editor = context.watch<EditorProvider>();

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: editor.offers.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            context.read<EditorProvider>().addSticker({
              "image": editor.offers[index]["image"],
              "x": 150.0,
              "y": 150.0,
              "width": 100.0,
              "height": 100.0,
            });

            Navigator.pop(context);
          },
          child: Image.network(editor.offers[index]["image"]),
        );
      },
    );
  }

  Widget godGraphics() {
    final editor = context.watch<EditorProvider>();

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: editor.gods.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            context.read<EditorProvider>().addSticker({
              "image": editor.gods[index]["image"],
              "x": 150.0,
              "y": 150.0,
              "width": 100.0,
              "height": 100.0,
            });

            Navigator.pop(context);
          },
          child: Image.network(editor.gods[index]["image"]),
        );
      },
    );
  }

  /// EFFECT PANEL
  Widget effectPanel() {
    final editor = context.watch<EditorProvider>();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.22,
        color: Colors.orange,

        child: Column(
          children: [
            /// TOP BAR
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Text(
                    "Effects",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    context.read<EditorProvider>().toggleEffectsPanel();
                  },
                ),
              ],
            ),

            /// SLIDERS
            Row(
              children: [
                const Icon(Icons.opacity, color: Colors.white),

                Expanded(
                  child: Slider(
                    value: editor.effectOpacity,
                    min: 0,
                    max: 1,
                    onChanged: (v) {
                      context.read<EditorProvider>().setOpacity(v);
                    },
                  ),
                ),

                const Icon(Icons.brightness_6, color: Colors.white),

                Expanded(
                  child: Slider(
                    value: editor.brightness,
                    min: 0,
                    max: 1,
                    onChanged: (v) {
                      context.read<EditorProvider>().setBrightness(v);
                    },
                  ),
                ),
              ],
            ),

            /// LOADING
            if (editor.loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              /// EFFECT LIST
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,

                  itemCount: editor.effects.length + 1,

                  itemBuilder: (context, index) {
                    /// REMOVE EFFECT
                    if (index == 0) {
                      return GestureDetector(
                        onTap: () {
                          context.read<EditorProvider>().setEffect(null);
                        },
                        child: Container(
                          width: 60,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: editor.effectTexture == null
                                  ? Colors.red
                                  : Colors.white,
                              width: editor.effectTexture == null ? 3 : 1,
                            ),
                            color: Colors.black26,
                          ),
                          child: const Center(
                            child: Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      );
                    }

                    /// EFFECT ITEM
                    final effect = editor.effects[index - 1];

                    return GestureDetector(
                      onTap: () {
                        context.read<EditorProvider>().setEffect(
                          effect["image"],
                        );
                      },
                      child: Container(
                        width: 60,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: editor.effectTexture == effect["image"]
                                ? Colors.red
                                : Colors.white,
                            width: editor.effectTexture == effect["image"]
                                ? 3
                                : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  effect["image"],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),

                            if (editor.effectTexture == effect["image"])
                              const Positioned(
                                right: 4,
                                bottom: 4,
                                child: Icon(
                                  Icons.check_circle,
                                  color: Colors.red,
                                  size: 18,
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
      ),
    );
  }

  void openSocialSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final editor = context.watch<EditorProvider>();

            return Container(
              height: 420,
              padding: const EdgeInsets.all(10),

              child: SingleChildScrollView(
                child: Column(
                  children: [
                    /// SHOW / HIDE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<bool>(
                          value: true,
                          groupValue: editor.showSocialIcons,
                          onChanged: (v) {
                            editor.toggleSocial(true);
                          },
                        ),
                        const Text("Show Icon"),

                        Radio<bool>(
                          value: false,
                          groupValue: editor.showSocialIcons,
                          onChanged: (v) {
                            editor.toggleSocial(false);
                          },
                        ),
                        const Text("Hide Icon"),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// STYLE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<String>(
                          value: "normal",
                          groupValue: editor.socialStyle,
                          onChanged: (v) {
                            editor.setSocialStyle(v!);
                          },
                        ),
                        const Text("Normal"),

                        Radio<String>(
                          value: "circle",
                          groupValue: editor.socialStyle,
                          onChanged: (v) {
                            editor.setSocialStyle(v!);
                          },
                        ),
                        const Text("Circle"),

                        Radio<String>(
                          value: "round",
                          groupValue: editor.socialStyle,
                          onChanged: (v) {
                            editor.setSocialStyle(v!);
                          },
                        ),
                        const Text("Round Border"),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// POSITION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<String>(
                          value: "left",
                          groupValue: editor.socialPosition,
                          onChanged: (v) {
                            editor.setSocialPosition(v!);
                          },
                        ),
                        const Text("Left"),

                        Radio<String>(
                          value: "right",
                          groupValue: editor.socialPosition,
                          onChanged: (v) {
                            editor.setSocialPosition(v!);
                          },
                        ),
                        const Text("Right"),

                        Radio<String>(
                          value: "top_left",
                          groupValue: editor.socialPosition,
                          onChanged: (v) {
                            editor.setSocialPosition(v!);
                          },
                        ),
                        const Text("Top Left"),

                        Radio<String>(
                          value: "top_right",
                          groupValue: editor.socialPosition,
                          onChanged: (v) {
                            editor.setSocialPosition(v!);
                          },
                        ),
                        const Text("Top Right"),
                      ],
                    ),

                    const SizedBox(height: 15),

                    /// SOCIAL CHECKBOXES
                    Wrap(
                      children: editor.socialIcons.map((icon) {
                        bool selected = editor.selectedSocial.any(
                          (e) => e["name"] == icon["name"],
                        );

                        return SizedBox(
                          width: 150,
                          child: CheckboxListTile(
                            title: Text(icon["name"]),
                            value: selected,
                            onChanged: (v) {
                              editor.toggleSocialIcon(icon, v!);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
