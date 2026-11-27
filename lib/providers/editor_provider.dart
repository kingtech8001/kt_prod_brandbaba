import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class EditorProvider extends ChangeNotifier {
  /// ---------------------------
  /// LOADING
  /// ---------------------------
  bool loading = false;

  /// ---------------------------
  /// API BASE URL
  /// ---------------------------
  final String baseUrl =
      "https://us-central1-pdf-merge-a77ae.cloudfunctions.net/api";

  /// ---------------------------
  /// JSON / API DATA
  /// ---------------------------
  List stickers = [];
  List backgrounds = [];
  List offers = [];
  List gods = [];
  List effects = [];
  List socialIcons = [];

  /// ---------------------------
  /// CANVAS ELEMENTS
  /// ---------------------------
  List<Map<String, dynamic>> texts = [];
  List<Map<String, dynamic>> images = [];
  List<Map<String, dynamic>> canvasStickers = [];

  int? selectedTextIndex;
  int? selectedImageIndex;
  int? selectedStickerIndex;

  /// ---------------------------
  /// BACKGROUND
  /// ---------------------------
  String? backgroundImage;
  Uint8List? backgroundBytes;
  String? selectedBackground;

  /// ---------------------------
  /// FRAME
  /// ---------------------------
  int selectedFrame = -1;

  List<bool> showIcons = [true, true, true, true, true, true];

  /// ---------------------------
  /// TOOLBAR
  /// ---------------------------
  String activeTool = "";

  /// ---------------------------
  /// EFFECTS
  /// ---------------------------
  String? effectTexture;

  double brightness = 0.0;

  double effectOpacity = 0.5;

  bool showEffectsPanel = false;

  /// ---------------------------
  /// SOCIAL ICONS
  /// ---------------------------
  bool showSocialIcons = false;

  String socialPosition = "top_left";

  String socialStyle = "normal";

  List selectedSocial = [];

  /// ---------------------------
  /// LOAD STICKERS (API)
  /// ---------------------------
  Future<void> loadStickers() async {
    try {
      loading = true;
      notifyListeners();

      final response = await http.get(Uri.parse("$baseUrl/stickers"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        stickers = data["stickers"];
      }
    } catch (e) {
      print("Sticker API Error: $e");
    }

    loading = false;
    notifyListeners();
  }

  /// ---------------------------
  /// LOAD BACKGROUNDS
  /// ---------------------------
  Future<void> loadBackgrounds() async {
    try {
      loading = true;
      notifyListeners();

      final response = await http.get(Uri.parse("$baseUrl/backgrounds"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        /// SAFE CHECK
        if (data != null && data["backgrounds"] != null) {
          backgrounds = List.from(data["backgrounds"]);
        } else {
          backgrounds = [];
        }
      } else {
        print("Background API ERROR: ${response.statusCode}");
        backgrounds = [];
      }
    } catch (e) {
      print("Background API Error: $e");
      backgrounds = [];
    }

    loading = false;
    notifyListeners();
  }

  /// ---------------------------
  /// LOAD GRAPHICS
  /// ---------------------------
  Future<void> loadGraphics() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://us-central1-pdf-merge-a77ae.cloudfunctions.net/api/graphics",
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        /// SUCCESS CHECK
        if (data["success"] == true && data["graphics"] != null) {
          offers = List.from(data["graphics"]["offers"] ?? []);
          gods = List.from(data["graphics"]["gods"] ?? []);
        } else {
          offers = [];
          gods = [];
        }
      } else {
        print("Graphics API ERROR: ${response.statusCode}");
        offers = [];
        gods = [];
      }
    } catch (e) {
      print("Graphics API Error: $e");
      offers = [];
      gods = [];
    }

    notifyListeners();
  }

  /// ---------------------------
  /// LOAD EFFECTS
  /// ---------------------------
  Future<void> loadEffects() async {
    try {
      loading = true;
      notifyListeners();

      final response = await http.get(Uri.parse("$baseUrl/effects"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        /// SAFE CHECK
        if (data != null && data["effects"] != null) {
          effects = List.from(data["effects"]);
        } else {
          effects = [];
        }
      } else {
        print("API ERROR: ${response.statusCode}");
        effects = [];
      }
    } catch (e) {
      print("effects API Error: $e");
      effects = [];
    }

    loading = false;
    notifyListeners();
  }

  /// ---------------------------
  /// LOAD SOCIAL ICONS
  /// ---------------------------
  Future<void> loadSocialIcons() async {
    final response = await rootBundle.loadString(
      "assets/json/social_icons.json",
    );

    final data = json.decode(response);

    socialIcons = data["social"];

    selectedSocial = List.from(socialIcons);

    notifyListeners();
  }

  /// ---------------------------
  /// TEXT FUNCTIONS
  /// ---------------------------

  /// ADD TEXT
  void addText(String value) {
    texts.add({
      "text": value,
      "x": 120.0,
      "y": 120.0,
      "width": 200.0,
      "height": 80.0,
      "size": 28.0,
      "color": Colors.white,
      "font": "Roboto",
    });
    selectedTextIndex = texts.length - 1;
    notifyListeners();
  }

  /// UPDATE TEXT
  void updateText(int index, String value) {
    texts[index]["text"] = value;
    notifyListeners();
  }

  /// DELETE TEXT
  void deleteText(int index) {
    texts.removeAt(index);
    selectedTextIndex = null;
    notifyListeners();
  }

  /// SELECT TEXT
  void selectText(int index) {
    selectedTextIndex = index;
    notifyListeners();
  }

  /// UPDATE POSITION + SIZE
  void updateTextRect(int index, Rect rect) {
    var text = texts[index];
    double oldWidth = text["width"];
    double oldHeight = text["height"];
    text["x"] = rect.left;
    text["y"] = rect.top;
    text["width"] = rect.width;
    text["height"] = rect.height;
    double scaleX = rect.width / oldWidth;
    double scaleY = rect.height / oldHeight;
    double scale = (scaleX + scaleY) / 2;
    text["size"] = (text["height"] * 0.6).clamp(10.0, 200.0);
    notifyListeners();
  }

  /// TEXT COLOR CHANGE
  void changeTextColor(Color color) {
    if (selectedTextIndex == null) return;
    texts[selectedTextIndex!]["color"] = color;
    notifyListeners();
  }

  /// FONT CHANGE
  void changeTextFont(String font) {
    if (selectedTextIndex == null) return;
    texts[selectedTextIndex!]["font"] = font;
    notifyListeners();
  }

  /// ---------------------------
  /// IMAGES
  /// ---------------------------

  /// ADD IMAGE
  void addImage(Map<String, dynamic> data) {
    images.add(data);

    selectedImageIndex = images.length - 1;

    selectedTextIndex = null;

    notifyListeners();
  }

  /// SELECT IMAGE
  void selectImage(int index) {
    selectedImageIndex = index;

    selectedTextIndex = null;

    selectedStickerIndex = null;

    notifyListeners();
  }

  /// DELETE IMAGE
  void deleteImage(int index) {
    images.removeAt(index);

    selectedImageIndex = null;

    notifyListeners();
  }

  /// UPDATE IMAGE POSITION / SIZE
  void updateImageRect(int index, Rect rect) {
    var img = images[index];

    img["x"] = rect.left;
    img["y"] = rect.top;

    img["width"] = rect.width.clamp(40.0, 600.0);
    img["height"] = rect.height.clamp(40.0, 600.0);

    notifyListeners();
  }

  /// FLIP IMAGE
  void flipImage(int index) {
    var img = images[index];

    img["flipX"] = !(img["flipX"] ?? false);

    notifyListeners();
  }

  /// ---------------------------
  /// CANVAS STICKERS
  /// ---------------------------

  /// ADD STICKER
  void addSticker(Map<String, dynamic> data) {
    canvasStickers.add(data);

    selectedStickerIndex = canvasStickers.length - 1;

    selectedTextIndex = null;
    selectedImageIndex = null;

    notifyListeners();
  }

  /// SELECT STICKER
  void selectSticker(int index) {
    selectedStickerIndex = index;

    selectedTextIndex = null;
    selectedImageIndex = null;

    notifyListeners();
  }

  /// DELETE STICKER
  void deleteSticker(int index) {
    canvasStickers.removeAt(index);

    selectedStickerIndex = null;

    notifyListeners();
  }

  /// UPDATE POSITION / SIZE
  void updateStickerRect(int index, Rect rect) {
    var s = canvasStickers[index];

    s["x"] = rect.left;
    s["y"] = rect.top;

    s["width"] = rect.width.clamp(30.0, 500.0);
    s["height"] = rect.height.clamp(30.0, 500.0);

    notifyListeners();
  }

  /// ---------------------------
  /// BACKGROUND IMAGE
  /// ---------------------------

  /// ---------------------------
  /// VIDEO PATH
  /// ---------------------------

  String? selectedVideoPath;

  /// SET BACKGROUND IMAGE
  void setBackgroundImage(String path, Uint8List bytes) {
    backgroundImage = path;
    backgroundBytes = bytes;

    /// REMOVE VIDEO
    selectedVideoPath = null;

    notifyListeners();
  }

  /// SET VIDEO
  void setVideo(String path) {
    selectedVideoPath = path;

    /// REMOVE IMAGE
    backgroundImage = null;
    backgroundBytes = null;

    notifyListeners();
  }

  /// SELECT BACKGROUND FROM LIST
  void selectBackground(String image) {
    selectedBackground = image;

    /// REMOVE VIDEO
    // videoPath = null;

    notifyListeners();
  }

  void clearSelection() {
    selectedTextIndex = null;
    selectedImageIndex = null;
    selectedStickerIndex = null;

    notifyListeners();
  }

  /// ---------------------------
  /// TOOLBAR
  /// ---------------------------

  void setTool(String tool) {
    activeTool = tool;
    notifyListeners();
  }

  /// ---------------------------
  /// FRAME
  /// ---------------------------

  void selectFrame(int index) {
    selectedFrame = index;
    activeTool = "Frames";
    notifyListeners();
  }

  void toggleFrameIcon(int index) {
    showIcons[index] = !showIcons[index];
    notifyListeners();
  }

  /// ---------------------------
  /// EFFECTS
  /// ---------------------------

  void toggleEffectsPanel() {
    showEffectsPanel = !showEffectsPanel;
    notifyListeners();
  }

  void setBrightness(double v) {
    brightness = v;
    notifyListeners();
  }

  void setOpacity(double v) {
    effectOpacity = v;
    notifyListeners();
  }

  void setEffect(String? img) {
    effectTexture = img;
    notifyListeners();
  }

  /// ---------------------------
  /// SOCIAL
  /// ---------------------------

  void toggleSocial(bool v) {
    showSocialIcons = v;
    notifyListeners();
  }

  void setSocialStyle(String style) {
    socialStyle = style;
    notifyListeners();
  }

  void setSocialPosition(String pos) {
    socialPosition = pos;
    notifyListeners();
  }

  void toggleSocialIcon(Map icon, bool value) {
    if (value) {
      if (!selectedSocial.any((e) => e["name"] == icon["name"])) {
        selectedSocial.add(icon);
      }
    } else {
      selectedSocial.removeWhere((e) => e["name"] == icon["name"]);
    }
    notifyListeners();
  }

  /// LOAD SOCIAL ICONS (API / JSON)
  void setSocialIcons(List data) {
    socialIcons = data;
    selectedSocial = List.from(data);
    notifyListeners();
  }
}
