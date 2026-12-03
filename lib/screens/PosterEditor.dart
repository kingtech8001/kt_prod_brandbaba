import 'dart:io';
import 'dart:math' as math;
import 'package:brand_baba/screens/frames/Frame13.dart';
import 'package:brand_baba/screens/frames/Frame14.dart';
import 'package:brand_baba/screens/frames/Frame15.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
import '../utils/snackbar_helper.dart';
import '../widgets/editable_image_overlay.dart';
import '../widgets/social_settings_sheet.dart';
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
      final editor = context.read<EditorProvider>();
      editor.resetEditor();
      editor.loadStickers();
      editor.loadEffects();
      editor.loadBackgrounds();
      editor.loadGraphics();
      editor.loadSocialIcons();
    });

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

      print("Loading video: ${widget.video}");

      // Download/cache file via DefaultCacheManager first to avoid iOS AVPlayer network permission OSStatus -12660
      final file = await DefaultCacheManager().getSingleFile(widget.video!);
      selectedVideoPath = file.path;

      _videoController = VideoPlayerController.file(File(file.path));
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.play();

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("VIDEO CACHE PLAY ERROR: $e");

      // Fallback to direct network playback
      try {
        if (widget.video == null) return;
        _videoController = VideoPlayerController.networkUrl(
          Uri.parse(widget.video!),
          httpHeaders: const {
            'User-Agent':
                'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1',
          },
        );
        await _videoController!.initialize();
        _videoController!.setLooping(true);
        _videoController!.play();

        if (mounted) {
          setState(() {});
        }
      } catch (fallbackError) {
        print("VIDEO INIT FALLBACK ERROR: $fallbackError");
      }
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

    final editor = context.read<EditorProvider>();
    if (editor.backgroundBytes != null) {
      return Image.memory(
        editor.backgroundBytes!,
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

  static const List<String> _posterFonts = [
    "Roboto",
    "Poppins",
    "Montserrat",
    "Lato",
    "Oswald",
    "Bebas Neue",
    "Anton",
    "Playfair Display",
    "Merriweather",
    "Lora",
    "Raleway",
    "Nunito",
    "Pacifico",
    "Dancing Script",
    "Lobster",
    "Caveat",
    "Permanent Marker",
    "Cinzel",
  ];

  /// FONT STYLE
  TextStyle getFontStyle(
    String font,
    double size,
    Color color, {
    bool bold = true,
    bool italic = false,
    bool underline = false,
  }) {
    final weight = bold ? FontWeight.bold : FontWeight.normal;
    final style = italic ? FontStyle.italic : FontStyle.normal;
    final decoration = underline
        ? TextDecoration.underline
        : TextDecoration.none;

    try {
      return GoogleFonts.getFont(
        font,
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontStyle: style,
        decoration: decoration,
        decorationColor: color,
        height: 1.05,
      );
    } catch (_) {
      return GoogleFonts.roboto(
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontStyle: style,
        decoration: decoration,
        decorationColor: color,
        height: 1.05,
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
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Enter Text"),

          content: TextField(
            controller: controller,
            autofocus: true,
            cursorColor: Colors.orange,
            decoration: InputDecoration(
              hintText: "Type your poster text...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.orange, width: 2),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  context.read<EditorProvider>().addText(controller.text);
                }
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text(
                "Add",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Edit Text
  void editText(int index) async {
    final editor = context.read<EditorProvider>();
    if (index < 0 || index >= editor.texts.length) return;
    TextEditingController controller = TextEditingController(
      text: editor.texts[index]["text"],
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Edit Text"),

          content: TextField(
            controller: controller,
            autofocus: true,
            cursorColor: Colors.orange,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.orange, width: 2),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  editor.updateText(index, controller.text);
                }
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text(
                "Update",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  /// COLOR
  void changeColor() {
    final editor = context.read<EditorProvider>();

    if (editor.selectedTextIndex == null) {
      SnackBarHelper.error(context, "Select a text item first");
      return;
    }

    Color pickerColor = editor.texts[editor.selectedTextIndex!]["color"];

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text(
                "Done",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  /// FONT SIZE + STYLE
  void changeFontSize() {
    final editor = context.read<EditorProvider>();

    if (editor.selectedTextIndex == null) {
      SnackBarHelper.error(context, "Select a text item first");
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final watched = sheetContext.watch<EditorProvider>();
        final idx = watched.selectedTextIndex;
        if (idx == null || idx < 0 || idx >= watched.texts.length) {
          return const SizedBox.shrink();
        }

        final textData = watched.texts[idx];
        final String currentFont = textData["font"] ?? "Roboto";
        final String previewText = (textData["text"] ?? "Sample").toString();
        final double currentSize = ((textData["size"] ?? 28.0) as num)
            .toDouble()
            .clamp(12.0, 100.0);
        final bool isBold = textData["bold"] ?? true;
        final bool isItalic = textData["italic"] ?? false;
        final bool isUnderline = textData["underline"] ?? false;

        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.62,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          "Font & Text Style",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text(
                          "Done",
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _fontFormatToggle(
                        label: "B",
                        fontWeight: FontWeight.bold,
                        selected: isBold,
                        onTap: watched.toggleTextBold,
                      ),
                      const SizedBox(width: 8),
                      _fontFormatToggle(
                        label: "I",
                        fontStyle: FontStyle.italic,
                        selected: isItalic,
                        onTap: watched.toggleTextItalic,
                      ),
                      const SizedBox(width: 8),
                      _fontFormatToggle(
                        label: "U",
                        decoration: TextDecoration.underline,
                        selected: isUnderline,
                        onTap: watched.toggleTextUnderline,
                      ),
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.format_size,
                        size: 18,
                        color: Colors.grey,
                      ),
                      Expanded(
                        child: Slider(
                          value: currentSize,
                          min: 12,
                          max: 100,
                          activeColor: Colors.orange,
                          onChanged: watched.changeTextSize,
                        ),
                      ),
                      SizedBox(
                        width: 34,
                        child: Text(
                          "${currentSize.round()}",
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 12),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: _posterFonts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, fontIndex) {
                      final font = _posterFonts[fontIndex];
                      final isSelected = currentFont == font;
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => watched.changeTextFont(font),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.orange.withValues(alpha: 0.1)
                                : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.orange
                                  : Colors.grey.shade200,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 118,
                                child: Text(
                                  font,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.orange.shade800
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  previewText.isEmpty
                                      ? "Sample Text"
                                      : previewText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: getFontStyle(
                                    font,
                                    18,
                                    Colors.black87,
                                    bold: isBold,
                                    italic: isItalic,
                                    underline: isUnderline,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.orange,
                                  size: 20,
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
      },
    );
  }

  Widget _fontFormatToggle({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    FontWeight fontWeight = FontWeight.w600,
    FontStyle fontStyle = FontStyle.normal,
    TextDecoration decoration = TextDecoration.none,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 38,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.orange : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Colors.orange : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            decoration: decoration,
            decorationColor: selected ? Colors.white : Colors.black87,
            color: selected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  /// ADD IMAGE
  Future<void> addImage() async {
    try {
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
          "rotation": 0.0,
        });
      }
    } catch (e) {
      print("Error picking image: $e");
      if (mounted) {
        SnackBarHelper.error(context, "Failed to pick image from gallery");
      }
    }
  }

  /// ADD STICKER
  void openStickerPicker() {
    final editor = context.read<EditorProvider>();

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
        SnackBarHelper.error(context, "Video still downloading... please wait");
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
          SnackBarHelper.success(context, "Video saved to gallery");
        } else {
          SnackBarHelper.error(context, "Video save failed");
        }
      } catch (e) {
        print("VIDEO SAVE ERROR: $e");

        SnackBarHelper.error(context, "Error saving video");
      }

      return;
    }

    /// IMAGE / POSTER SAVE
    final editor = context.read<EditorProvider>();
    if (editor.selectedImageIndex != null ||
        editor.selectedTextIndex != null ||
        editor.selectedStickerIndex != null) {
      editor.clearSelection();
      await WidgetsBinding.instance.endOfFrame;
    }

    Uint8List? image = await screenshotController.capture();

    if (image == null) return;

    final result = await SaverGallery.saveImage(
      image,
      quality: 100,
      name: "poster_${DateTime.now().millisecondsSinceEpoch}",
      androidExistNotSave: false,
    );

    if (result.isSuccess) {
      SnackBarHelper.success(context, "Poster saved");
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return true;

    if (Platform.isIOS) {
      var status = await Permission.photos.request();
      if (status.isGranted || status.isLimited) {
        return true;
      }
      var currentStatus = await Permission.photos.status;
      if (currentStatus.isGranted || currentStatus.isLimited) {
        return true;
      }
      if (mounted) {
        SnackBarHelper.error(
          context,
          "Media permission required to save posters",
        );
      }
      return false;
    }

    if (Platform.isAndroid) {
      var statusPhotos = await Permission.photos.request();
      if (statusPhotos.isGranted || statusPhotos.isLimited) {
        return true;
      }

      var statusVideos = await Permission.videos.request();
      if (statusVideos.isGranted || statusVideos.isLimited) {
        return true;
      }

      var statusStorage = await Permission.storage.request();
      if (statusStorage.isGranted) {
        return true;
      }

      if (mounted) {
        SnackBarHelper.error(
          context,
          "Media permission required to save posters",
        );
      }
      return false;
    }

    return true;
  }

  /// Background Image
  Future<void> pickBackgroundImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);

      if (file != null) {
        Uint8List bytes = await file.readAsBytes();

        context.read<EditorProvider>().setBackgroundImage(file.path, bytes);

        /// VIDEO CLEAR (UI side)
        _videoController?.dispose();
        _videoController = null;
      }
    } catch (e) {
      print("Error picking background image: $e");
      if (mounted) {
        SnackBarHelper.error(context, "Failed to pick background image");
      }
    }
  }

  /// PICK VIDEO
  Future<void> pickVideo() async {
    try {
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
    } catch (e) {
      print("Error picking video: $e");
      if (mounted) {
        SnackBarHelper.error(context, "Failed to pick video");
      }
    }
  }

  /// PICK IMAGE
  Future<void> pickCanvasImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);

      if (file != null) {
        Uint8List bytes = await file.readAsBytes();

        context.read<EditorProvider>().setBackgroundImage(file.path, bytes);
      }
    } catch (e) {
      print("Error picking canvas image: $e");
      if (mounted) {
        SnackBarHelper.error(context, "Failed to pick image");
      }
    }
  }

  void openBackgroundPicker() {
    final editor = context.read<EditorProvider>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  "Choose Background",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  pickBackgroundImage();
                },
                icon: const Icon(
                  Icons.photo_library,
                  size: 18,
                  color: Colors.orange,
                ),
                label: const Text(
                  "Gallery",
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),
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
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text(
                "Close",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  bool _hasChanges(EditorProvider editor) {
    return editor.selectedFrame != -1 ||
        editor.texts.isNotEmpty ||
        editor.images.isNotEmpty ||
        editor.canvasStickers.isNotEmpty ||
        editor.backgroundImage != null ||
        editor.selectedBackground != null ||
        editor.effectTexture != null ||
        editor.brightness != 0.0;
  }

  Future<bool> _showBackConfirmationDialog(BuildContext context) async {
    final editor = context.read<EditorProvider>();
    if (!_hasChanges(editor)) {
      editor.resetEditor();
      return true;
    }

    final String? action = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Unsaved Changes"),
          content: const Text(
            "You have unsaved changes on this poster. What would you like to do?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, "cancel"),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, "discard"),
              child: const Text("Discard", style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, "save"),
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (action == "discard") {
      editor.resetEditor();
      return true;
    } else if (action == "save") {
      bool ok = await requestPermission();
      if (ok) {
        await savePoster();
        editor.resetEditor();
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<EditorProvider>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showBackConfirmationDialog(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black12,
          title: const Text("Poster Editor"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldPop = await _showBackConfirmationDialog(context);
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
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
      ),
    );
  }

  /// CANVAS
  Widget canvas() {
    final editor = context.watch<EditorProvider>();
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
          final selectedImageIdx = editor.selectedImageIndex;
          final selectedTextIdx = editor.selectedTextIndex;
          final hasSelectedImage =
              selectedImageIdx != null &&
              selectedImageIdx >= 0 &&
              selectedImageIdx < editor.images.length &&
              !editor.showEffectsPanel;
          final hasSelectedText =
              !hasSelectedImage &&
              selectedTextIdx != null &&
              selectedTextIdx >= 0 &&
              selectedTextIdx < editor.texts.length &&
              !editor.showEffectsPanel;

          return Stack(
            children: [
              Screenshot(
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
                        else if (widget.mode == "video" &&
                            _videoController == null &&
                            editor.selectedVideoPath == null)
                          Positioned.fill(
                            child: Center(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: pickVideo,
                                icon: const Icon(Icons.video_library),
                                label: const Text("Select Video"),
                              ),
                            ),
                          )
                        /// SELECT IMAGE BUTTON
                        else if (widget.mode == "image" &&
                            editor.backgroundImage == null &&
                            editor.backgroundBytes == null &&
                            editor.selectedBackground == null &&
                            widget.image == null)
                          Positioned.fill(
                            child: Center(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: pickBackgroundImage,
                                icon: const Icon(Icons.image),
                                label: const Text("Select Image"),
                              ),
                            ),
                          ),

                        /// IMAGE BACKGROUND
                        /// 1. USER PICKED GALLERY BACKGROUND
                        if (editor.backgroundBytes != null)
                          Positioned.fill(
                            child: Image.memory(
                              editor.backgroundBytes!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: Colors.grey),
                            ),
                          )
                        else if (editor.backgroundImage != null)
                          Positioned.fill(
                            child: Image.file(
                              File(editor.backgroundImage!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: Colors.grey),
                            ),
                          )
                        /// 2. BACKGROUND IMAGE (API / SELECTED)
                        else if (editor.selectedBackground != null)
                          Positioned.fill(
                            child: Image.network(
                              editor.selectedBackground!,
                              fit: BoxFit.cover,
                            ),
                          )
                        /// 3. INITIAL IMAGE (fallback)
                        else if (widget.image != null)
                          Positioned.fill(child: loadImage(widget.image!)),

                        /// BRIGHTNESS EFFECT
                        if (editor.brightness > 0)
                          Positioned.fill(
                            child: Container(
                              color: Colors.white.withOpacity(
                                editor.brightness,
                              ),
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
                        ...List.generate(
                          editor.images.length,
                          (i) => imageWidget(i, canvasSize),
                        ),

                        /// TEXTS
                        ...List.generate(
                          editor.texts.length,
                          (i) => textWidget(i, canvasSize),
                        ),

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
                        if (editor.showSocialIcons &&
                            editor.selectedSocial.isNotEmpty)
                          Positioned(
                            top: editor.socialPosition.contains("bottom")
                                ? null
                                : 20,
                            bottom: editor.socialPosition.contains("bottom")
                                ? 20
                                : null,
                            left: editor.socialPosition.contains("left")
                                ? 20
                                : null,
                            right: editor.socialPosition.contains("right")
                                ? 20
                                : null,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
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
                                      borderRadius:
                                          editor.socialStyle == "round"
                                          ? BorderRadius.circular(8)
                                          : null,
                                      border: editor.socialStyle == "round"
                                          ? Border.all(
                                              color: Colors.orange.withValues(
                                                alpha: 0.65,
                                              ),
                                              width: 1.2,
                                            )
                                          : null,
                                      boxShadow: editor.socialStyle == "normal"
                                          ? null
                                          : const [
                                              BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 4,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
                                    ),
                                    child: Image.network(
                                      icon["image"],
                                      width: 22,
                                      height: 22,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.public,
                                        size: 20,
                                        color: Colors.grey,
                                      ),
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
              if (hasSelectedImage || hasSelectedText)
                Positioned(
                  bottom: 12,
                  left: 16,
                  right: 16,
                  child: ImageRotationBar(
                    rotation: hasSelectedImage
                        ? ((editor.images[selectedImageIdx]["rotation"] ?? 0.0)
                                  as num)
                              .toDouble()
                        : ((editor.texts[selectedTextIdx!]["rotation"] ?? 0.0)
                                  as num)
                              .toDouble(),
                    onRotationChanged: (radians) {
                      final provider = context.read<EditorProvider>();
                      if (hasSelectedImage) {
                        provider.setImageRotation(selectedImageIdx, radians);
                      } else {
                        provider.setTextRotation(selectedTextIdx!, radians);
                      }
                    },
                    onRotateLeft90: () {
                      final provider = context.read<EditorProvider>();
                      if (hasSelectedImage) {
                        provider.rotateImageBy(selectedImageIdx, -math.pi / 2);
                      } else {
                        provider.rotateTextBy(selectedTextIdx!, -math.pi / 2);
                      }
                    },
                    onRotateRight90: () {
                      final provider = context.read<EditorProvider>();
                      if (hasSelectedImage) {
                        provider.rotateImageBy(selectedImageIdx, math.pi / 2);
                      } else {
                        provider.rotateTextBy(selectedTextIdx!, math.pi / 2);
                      }
                    },
                    onReset: () {
                      final provider = context.read<EditorProvider>();
                      if (hasSelectedImage) {
                        provider.setImageRotation(selectedImageIdx, 0.0);
                      } else {
                        provider.setTextRotation(selectedTextIdx!, 0.0);
                      }
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// IMAGE
  Widget imageWidget(int index, Size canvasSize) {
    final editor = context.watch<EditorProvider>();

    var img = editor.images[index];

    bool isSelected = editor.selectedImageIndex == index;
    final rect = Rect.fromLTWH(
      (img["x"] as num).toDouble(),
      (img["y"] as num).toDouble(),
      (img["width"] as num).toDouble(),
      (img["height"] as num).toDouble(),
    );
    final rotation = ((img["rotation"] ?? 0.0) as num).toDouble();
    final flipX = img["flipX"] == true;

    return EditableImageOverlay(
      key: ValueKey("image_$index"),
      rect: rect,
      rotation: rotation,
      flipX: flipX,
      isSelected: isSelected,
      canvasSize: canvasSize,
      onSelect: () {
        context.read<EditorProvider>().selectImage(index);
      },
      onRectChanged: (newRect) {
        context.read<EditorProvider>().updateImageRect(index, newRect);
      },
      onRotationChanged: (radians) {
        context.read<EditorProvider>().setImageRotation(index, radians);
      },
      onFlip: () {
        context.read<EditorProvider>().flipImage(index);
      },
      onRotate90: () {
        context.read<EditorProvider>().rotateImageBy(index, math.pi / 2);
      },
      onDelete: () {
        context.read<EditorProvider>().deleteImage(index);
      },
      child: img["bytes"] != null
          ? Image.memory(
              img["bytes"],
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            )
          : (img["path"] != null && img["path"].toString().startsWith("http")
                ? Image.network(
                    img["path"],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  )
                : Image.file(
                    File(img["path"] ?? ""),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  )),
    );
  }

  /// TEXT
  Widget textWidget(int index, Size canvasSize) {
    final editor = context.watch<EditorProvider>();

    var text = editor.texts[index];

    bool isSelected = editor.selectedTextIndex == index;
    final rect = Rect.fromLTWH(
      (text["x"] as num).toDouble(),
      (text["y"] as num).toDouble(),
      (text["width"] as num).toDouble(),
      (text["height"] as num).toDouble(),
    );
    final rotation = ((text["rotation"] ?? 0.0) as num).toDouble();

    return EditableImageOverlay(
      key: ValueKey("text_$index"),
      rect: rect,
      rotation: rotation,
      isSelected: isSelected,
      canvasSize: canvasSize,
      onSelect: () {
        context.read<EditorProvider>().selectText(index);
      },
      onRectChanged: (newRect) {
        context.read<EditorProvider>().updateTextRect(index, newRect);
      },
      onRotationChanged: (radians) {
        context.read<EditorProvider>().setTextRotation(index, radians);
      },
      actions: [
        OverlayActionItem(
          icon: Icons.edit_outlined,
          color: Colors.black87,
          tooltip: "Edit",
          onTap: () => editText(index),
        ),
        OverlayActionItem(
          icon: Icons.text_fields,
          color: Colors.orange.shade700,
          tooltip: "Font & Style",
          onTap: changeFontSize,
        ),
        OverlayActionItem(
          icon: Icons.palette_outlined,
          color: Colors.blueGrey.shade700,
          tooltip: "Color",
          onTap: changeColor,
        ),
        OverlayActionItem(
          icon: Icons.rotate_right,
          color: Colors.orange.shade700,
          tooltip: "Rotate 90°",
          onTap: () {
            context.read<EditorProvider>().rotateTextBy(index, math.pi / 2);
          },
        ),
        OverlayActionItem(
          icon: Icons.delete_outline,
          color: Colors.redAccent,
          tooltip: "Delete",
          onTap: () {
            context.read<EditorProvider>().deleteText(index);
          },
        ),
      ],
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(4),
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(
            text["text"],
            textAlign: TextAlign.center,
            style: getFontStyle(
              text["font"] ?? "Roboto",
              ((text["size"] ?? 28.0) as num).toDouble(),
              text["color"] ?? Colors.white,
              bold: text["bold"] ?? true,
              italic: text["italic"] ?? false,
              underline: text["underline"] ?? false,
            ),
          ),
        ),
      ),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(icons.length, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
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
            ),
          );
        }),
      ),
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
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const SocialSettingsSheet(),
    );
  }
}
