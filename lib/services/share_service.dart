import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

/// Pictures and files out of the app: share sheet and photo library.
class ShareService {
  ShareService._();

  /// Screen rect of the widget behind [context] (the tapped button). Since
  /// iOS 26 the share sheet needs a non-empty source rect on iPhone too,
  /// otherwise it silently refuses to open.
  static Rect originOf(BuildContext? context) {
    final box = context?.findRenderObject();
    if (box is RenderBox && box.hasSize && box.attached) {
      final r = box.localToGlobal(Offset.zero) & box.size;
      if (!r.isEmpty) return r;
    }
    // Fallback: a small rect in the lower middle of the screen.
    final view = ui.PlatformDispatcher.instance.implicitView;
    final size = view == null ? const Size(400, 800) : view.physicalSize / view.devicePixelRatio;
    return Rect.fromCenter(center: Offset(size.width / 2, size.height - 80), width: 2, height: 2);
  }

  /// PNG of the widget behind [boundaryKey], or null.
  static Future<Uint8List?> capture(GlobalKey boundaryKey, {double pixelRatio = 3}) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Capture failed: $e');
      return null;
    }
  }

  /// Opens the system share sheet with a picture.
  static Future<bool> sharePng(Uint8List bytes, {required String fileName, BuildContext? origin}) async {
    final rect = originOf(origin);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${_safe(fileName)}');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(file.path, mimeType: 'image/png')], sharePositionOrigin: rect);
      return true;
    } catch (e) {
      debugPrint('Share failed: $e');
      return false;
    }
  }

  /// Saves a picture to the photo library (asks for add-only access once).
  static Future<bool> saveToPhotos(Uint8List bytes) async {
    try {
      if (!await Gal.hasPermission()) {
        if (!await Gal.requestPermission()) return false;
      }
      await Gal.putImageBytes(bytes, name: 'pixi');
      return true;
    } catch (e) {
      debugPrint('Saving to photos failed: $e');
      return false;
    }
  }

  /// Share a file that already exists (e.g. the JSON export).
  static Future<bool> shareFile(String path, {String? mimeType, BuildContext? origin}) async {
    try {
      await Share.shareXFiles([XFile(path, mimeType: mimeType)], sharePositionOrigin: originOf(origin));
      return true;
    } catch (e) {
      debugPrint('Share failed: $e');
      return false;
    }
  }

  /// File names from habit names may contain spaces, umlauts or "?".
  static String _safe(String name) {
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final ext = dot > 0 ? name.substring(dot) : '';
    final clean = base.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_').replaceAll(RegExp(r'_+'), '_');
    return '${clean.isEmpty ? 'pixi' : clean}$ext';
  }
}
