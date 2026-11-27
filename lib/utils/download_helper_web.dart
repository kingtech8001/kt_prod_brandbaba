import 'dart:html' as html;
import 'dart:typed_data';

/// IMAGE DOWNLOAD
void downloadImage(Uint8List bytes) {
  final blob = html.Blob([bytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: url)
    ..setAttribute("download", "poster.png")
    ..click();

  html.Url.revokeObjectUrl(url);
}

/// VIDEO DOWNLOAD
void downloadVideo(String url) {
  final anchor = html.AnchorElement(href: url)
    ..setAttribute("download", "poster_video.mp4")
    ..click();
}
