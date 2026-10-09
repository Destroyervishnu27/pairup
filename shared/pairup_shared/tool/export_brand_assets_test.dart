// Renders the app icon, splash and web icon PNGs from the logo painter.
//
// Run from shared/pairup_shared after changing the logo:
//   flutter test tool/export_brand_assets_test.dart
// then regenerate the native icons and splash in each mobile app:
//   dart run flutter_launcher_icons && dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

const _repoRoot = '../..';

/// Draws the mark on a [size] × [size] canvas.
///
/// [tile] draws the gradient square with [cornerRadius] (viewBox units, 0 = full bleed).
/// [heartScale] shrinks the hearts around the centre to fit icon safe zones.
Future<void> _export(
  String path, {
  required int size,
  bool tile = true,
  double cornerRadius = 0,
  double heartScale = 1,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final canvasSize = Size.square(size.toDouble());

  if (tile) {
    final rect = Offset.zero & canvasSize;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius * size / 160)),
      Paint()..shader = PairUpColors.brandGradient.createShader(rect),
    );
  }
  if (heartScale > 0) {
    final inset = size * (1 - heartScale) / 2;
    canvas
      ..save()
      ..translate(inset, inset);
    const PairUpLogoPainter(showTile: false).paint(canvas, canvasSize * heartScale);
    canvas.restore();
  }

  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('$_repoRoot/$path')..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('export brand assets', (tester) async {
    await tester.runAsync(() async {
      // Store / launcher icon: full-bleed square, the platforms round the corners.
      await _export('docs/assets/app_icon_1024.png', size: 1024);
      // Android adaptive icon layers; the hearts stay inside the 66% safe zone.
      await _export('docs/assets/app_icon_foreground.png', size: 1024, tile: false, heartScale: 0.6);
      await _export('docs/assets/app_icon_background.png', size: 1024, heartScale: 0);
      // Native splash: white hearts, shown on solid Pair Pink.
      await _export('docs/assets/splash_logo.png', size: 1152, tile: false, heartScale: 0.5);

      // Admin web icons.
      const web = 'Admin App/Web/web';
      await _export('$web/favicon.png', size: 32, cornerRadius: 40);
      await _export('$web/icons/Icon-192.png', size: 192, cornerRadius: 40);
      await _export('$web/icons/Icon-512.png', size: 512, cornerRadius: 40);
      await _export('$web/icons/Icon-maskable-192.png', size: 192, heartScale: 0.8);
      await _export('$web/icons/Icon-maskable-512.png', size: 512, heartScale: 0.8);
    });
  });
}
