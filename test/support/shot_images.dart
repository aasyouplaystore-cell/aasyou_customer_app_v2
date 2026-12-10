// Stand-in pictures for the screenshot harness. Network images cannot load in a widget test, so fixtures
// give every product / store / banner image a key like `shots/img/atta.png`: CustomImageContainer loads
// any non-http path with Image.asset, and [ShotAssetBundle] (installed as the app's DefaultAssetBundle)
// answers those keys with PNGs drawn here with dart:ui - a simple "packshot" (pack, jar, bottle or fruit in
// a category colour with a short label), a banner, a store logo or an avatar. Every other key goes to the
// real rootBundle, so the app's own assets still load.
//
// [renderShotImages] must run outside the fake-async zone (setUpAll) and after the fonts are loaded.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// What a stand-in picture shows.
enum ShotArt { pack, jar, bottle, fruit, veg, banner, logo, avatar, category, market }

/// One stand-in picture: [label] is printed on it; [accent] is a second colour (label band, gradient end).
class ShotImageSpec {
  const ShotImageSpec(this.art, this.color, this.label, {this.accent, this.subtitle});

  final ShotArt art;
  final Color color;
  final String label;
  final Color? accent;

  /// Second line on banners.
  final String? subtitle;

  Size get size => switch (art) {
        ShotArt.banner => const Size(1200, 520),
        ShotArt.market => const Size(800, 480),
        _ => const Size(360, 360),
      };
}

/// Draws every spec of [catalog] (key -> spec) to PNG bytes.
Future<Map<String, Uint8List>> renderShotImages(Map<String, ShotImageSpec> catalog) async {
  final out = <String, Uint8List>{};
  for (final entry in catalog.entries) {
    out[entry.key] = await _render(entry.value);
  }
  return out;
}

/// The app's asset bundle plus the generated `shots/` pictures.
class ShotAssetBundle extends AssetBundle {
  ShotAssetBundle(this.images);

  final Map<String, Uint8List> images;

  /// `shots/` keys that were asked for but are not in the catalog (they fail like a missing asset).
  final Set<String> missing = {};

  Uint8List? _image(String key) {
    if (!key.startsWith('shots/')) return null;
    final bytes = images[key];
    if (bytes == null) missing.add(key);
    return bytes;
  }

  @override
  Future<ByteData> load(String key) {
    final bytes = _image(key);
    if (bytes != null) return Future.value(ByteData.sublistView(bytes));
    return rootBundle.load(key);
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) {
    final bytes = _image(key);
    if (bytes != null) return ui.ImmutableBuffer.fromUint8List(bytes);
    return rootBundle.loadBuffer(key);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) => rootBundle.loadString(key, cache: cache);

  @override
  Future<T> loadStructuredData<T>(String key, Future<T> Function(String value) parser) =>
      rootBundle.loadStructuredData(key, parser);

  @override
  Future<T> loadStructuredBinaryData<T>(String key, FutureOr<T> Function(ByteData data) parser) =>
      rootBundle.loadStructuredBinaryData(key, parser);

  @override
  void evict(String key) => rootBundle.evict(key);

  @override
  void clear() => rootBundle.clear();
}

Future<Uint8List> _render(ShotImageSpec spec) async {
  final size = spec.size;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Offset.zero & size);
  switch (spec.art) {
    case ShotArt.banner:
    case ShotArt.market:
      _banner(canvas, size, spec);
    case ShotArt.logo:
    case ShotArt.avatar:
      _round(canvas, size, spec);
    case ShotArt.fruit:
    case ShotArt.veg:
      _produce(canvas, size, spec);
    case ShotArt.category:
      _category(canvas, size, spec);
    case ShotArt.pack:
    case ShotArt.jar:
    case ShotArt.bottle:
      _pack(canvas, size, spec);
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

Color _shade(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

void _text(Canvas canvas, String text, Rect box,
    {required double fontSize, Color color = const Color(0xFF1F1F1F), FontWeight weight = FontWeight.w700}) {
  final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
    textAlign: TextAlign.center,
    maxLines: 3,
    ellipsis: '…',
    fontFamily: 'LexendDeca',
    fontSize: fontSize,
    fontWeight: weight,
    height: 1.1,
  ))
    ..pushStyle(ui.TextStyle(color: color))
    ..addText(text);
  final paragraph = builder.build()..layout(ui.ParagraphConstraints(width: box.width));
  canvas.drawParagraph(paragraph, Offset(box.left, box.center.dy - paragraph.height / 2));
}

void _shadow(Canvas canvas, RRect shape) {
  canvas.drawRRect(
    shape.shift(const Offset(0, 8)),
    Paint()
      ..color = const Color(0x33000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
}

void _pack(Canvas canvas, Size size, ShotImageSpec spec) {
  final w = size.width;
  final h = size.height;
  final accent = spec.accent ?? _shade(spec.color, 0.35);
  late RRect body;
  switch (spec.art) {
    case ShotArt.bottle:
      body = RRect.fromRectAndRadius(Rect.fromLTWH(w * .32, h * .22, w * .36, h * .68), Radius.circular(w * .08));
      final neck = RRect.fromRectAndRadius(Rect.fromLTWH(w * .43, h * .10, w * .14, h * .14), Radius.circular(w * .03));
      _shadow(canvas, body);
      canvas.drawRRect(neck, Paint()..color = _shade(spec.color, -0.05));
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * .41, h * .06, w * .18, h * .06), Radius.circular(w * .02)),
          Paint()..color = const Color(0xFFD32F2F));
    case ShotArt.jar:
      body = RRect.fromRectAndRadius(Rect.fromLTWH(w * .24, h * .24, w * .52, h * .64), Radius.circular(w * .10));
      _shadow(canvas, body);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * .27, h * .14, w * .46, h * .12), Radius.circular(w * .03)),
          Paint()..color = _shade(spec.color, -0.15));
    default:
      body = RRect.fromRectAndRadius(Rect.fromLTWH(w * .20, h * .12, w * .60, h * .78), Radius.circular(w * .05));
      _shadow(canvas, body);
  }
  final rect = body.outerRect;
  canvas.drawRRect(
    body,
    Paint()
      ..shader = ui.Gradient.linear(rect.topLeft, rect.topRight, [
        _shade(spec.color, 0.08),
        spec.color,
        _shade(spec.color, -0.08),
      ], [0, .55, 1]),
  );
  if (spec.art == ShotArt.pack) {
    // Crimped top seal.
    canvas.drawRect(Rect.fromLTWH(rect.left, rect.top, rect.width, h * .05), Paint()..color = _shade(spec.color, -0.12));
  }
  // Label band with the product name.
  final band = Rect.fromLTWH(rect.left + rect.width * .08, rect.top + rect.height * .36, rect.width * .84,
      rect.height * .34);
  canvas.drawRRect(RRect.fromRectAndRadius(band, Radius.circular(w * .03)), Paint()..color = accent);
  _text(canvas, spec.label, band.deflate(w * .02),
      fontSize: spec.label.length > 10 ? w * .065 : w * .085,
      color: accent.computeLuminance() > .5 ? const Color(0xFF1F1F1F) : const Color(0xFFFFFFFF));
  // Highlight.
  canvas.drawRect(
    Rect.fromLTWH(rect.left + rect.width * .10, rect.top + rect.height * .05, rect.width * .06, rect.height * .88),
    Paint()..color = const Color(0x22FFFFFF),
  );
}

void _produce(Canvas canvas, Size size, ShotImageSpec spec) {
  final w = size.width;
  final h = size.height;
  final centres = spec.art == ShotArt.fruit
      ? [Offset(w * .38, h * .55), Offset(w * .62, h * .55), Offset(w * .50, h * .36)]
      : [Offset(w * .50, h * .50)];
  final r = spec.art == ShotArt.fruit ? w * .19 : w * .30;
  for (final c in centres) {
    canvas.drawCircle(c.translate(0, 8), r, Paint()..color = const Color(0x22000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(c.translate(-r * .35, -r * .35), r * 1.4, [
          _shade(spec.color, 0.18),
          spec.color,
          _shade(spec.color, -0.15),
        ], [0, .6, 1]),
    );
    final leaf = Path()
      ..moveTo(c.dx, c.dy - r * .9)
      ..quadraticBezierTo(c.dx + r * .5, c.dy - r * 1.4, c.dx + r * .7, c.dy - r * 1.0)
      ..quadraticBezierTo(c.dx + r * .3, c.dy - r * .7, c.dx, c.dy - r * .9);
    canvas.drawPath(leaf, Paint()..color = spec.accent ?? const Color(0xFF2E7D32));
  }
}

void _category(Canvas canvas, Size size, ShotImageSpec spec) {
  final w = size.width;
  // A small group of packs in the category colour, like a category thumbnail.
  _pack(canvas, Size(w * .78, w * .78), ShotImageSpec(ShotArt.pack, _shade(spec.color, -0.05), '', accent: _shade(spec.color, .3)));
  canvas.save();
  canvas.translate(w * .30, w * .22);
  _pack(canvas, Size(w * .72, w * .72), ShotImageSpec(ShotArt.jar, spec.color, spec.label, accent: spec.accent));
  canvas.restore();
}

void _round(Canvas canvas, Size size, ShotImageSpec spec) {
  final w = size.width;
  final c = Offset(w / 2, size.height / 2);
  canvas.drawRect(Offset.zero & size, Paint()..color = spec.accent ?? _shade(spec.color, 0.42));
  canvas.drawCircle(c, w * .40, Paint()..color = spec.color);
  _text(canvas, spec.label, Rect.fromCenter(center: c, width: w * .70, height: w * .5),
      fontSize: spec.label.length > 2 ? w * .14 : w * .26, color: const Color(0xFFFFFFFF), weight: FontWeight.w800);
}

void _banner(Canvas canvas, Size size, ShotImageSpec spec) {
  final w = size.width;
  final h = size.height;
  final end = spec.accent ?? _shade(spec.color, 0.2);
  canvas.drawRect(
    Offset.zero & size,
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, h), [spec.color, end]),
  );
  // Decorative circles.
  canvas.drawCircle(Offset(w * .88, h * .18), h * .45, Paint()..color = const Color(0x1FFFFFFF));
  canvas.drawCircle(Offset(w * .78, h * 1.05), h * .55, Paint()..color = const Color(0x14FFFFFF));
  if (spec.art == ShotArt.market) {
    // A shop front, no text: the app prints the market / store name over its own picture.
    _shopFront(canvas, Rect.fromLTWH(w * .18, h * .14, w * .64, h * .80), spec.color);
    return;
  }
  if (spec.art == ShotArt.banner) {
    // A few packs on the right.
    for (final (i, color) in [const Color(0xFFFFF3E0), const Color(0xFFFFE082), const Color(0xFFFFFFFF)].indexed) {
      final x = w * (.62 + i * .11);
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, h * (.28 + (i.isOdd ? .08 : 0)), w * .10, h * .58), Radius.circular(w * .012));
      _shadow(canvas, rect);
      canvas.drawRRect(rect, Paint()..color = color);
      canvas.drawRect(Rect.fromLTWH(x + w * .012, h * (.48 + (i.isOdd ? .08 : 0)), w * .076, h * .14), Paint()..color = spec.color.withValues(alpha: .65));
    }
  }
  final textWidth = spec.art == ShotArt.banner ? w * .52 : w * .84;
  final title = ui.ParagraphBuilder(ui.ParagraphStyle(
    fontFamily: 'LexendDeca',
    fontSize: spec.art == ShotArt.banner ? h * .15 : h * .13,
    fontWeight: FontWeight.w800,
    maxLines: 2,
    height: 1.05,
  ))
    ..pushStyle(ui.TextStyle(color: const Color(0xFFFFFFFF)))
    ..addText(spec.label);
  final p = title.build()..layout(ui.ParagraphConstraints(width: textWidth));
  final left = w * .07;
  var top = spec.art == ShotArt.banner ? h * .20 : h * .52;
  canvas.drawParagraph(p, Offset(left, top));
  top += p.height + h * .04;
  if (spec.subtitle != null) {
    final sub = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontFamily: 'LexendDeca',
      fontSize: h * .07,
      fontWeight: FontWeight.w500,
      maxLines: 2,
    ))
      ..pushStyle(ui.TextStyle(color: const Color(0xE6FFFFFF)))
      ..addText(spec.subtitle!);
    final s = sub.build()..layout(ui.ParagraphConstraints(width: textWidth));
    canvas.drawParagraph(s, Offset(left, top));
    top += s.height + h * .06;
  }
  if (spec.art == ShotArt.banner) {
    final chip = RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w * .17, h * .13), Radius.circular(h * .065));
    canvas.drawRRect(chip, Paint()..color = const Color(0xFFFFFFFF));
    _text(canvas, 'Shop now', chip.outerRect, fontSize: h * .055, color: spec.color);
  }
}

void _shopFront(Canvas canvas, Rect r, Color color) {
  final body = Rect.fromLTWH(r.left, r.top + r.height * .30, r.width, r.height * .70);
  canvas.drawRRect(RRect.fromRectAndRadius(body, Radius.circular(r.width * .02)), Paint()..color = const Color(0xFFFFF8EE));
  // Striped awning.
  const stripes = 8;
  final stripeW = r.width / stripes;
  for (var i = 0; i < stripes; i++) {
    final x = r.left + i * stripeW;
    final path = Path()
      ..moveTo(x, r.top + r.height * .12)
      ..lineTo(x + stripeW, r.top + r.height * .12)
      ..lineTo(x + stripeW, r.top + r.height * .30)
      ..arcToPoint(Offset(x, r.top + r.height * .30), radius: Radius.circular(stripeW / 2))
      ..close();
    canvas.drawPath(path, Paint()..color = i.isEven ? _shade(color, -0.05) : const Color(0xFFFFFFFF));
  }
  canvas.drawRect(Rect.fromLTWH(r.left - r.width * .02, r.top + r.height * .06, r.width * 1.04, r.height * .07),
      Paint()..color = _shade(color, -0.18));
  // Door and two shelves of goods.
  final door = Rect.fromLTWH(r.left + r.width * .40, body.top + body.height * .30, r.width * .20, body.height * .70);
  canvas.drawRect(door, Paint()..color = _shade(color, -0.10));
  for (final left in [r.left + r.width * .06, r.left + r.width * .66]) {
    final window = Rect.fromLTWH(left, body.top + body.height * .18, r.width * .28, body.height * .52);
    canvas.drawRect(window, Paint()..color = const Color(0xFFBFE3F2));
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < 3; col++) {
        final c = [const Color(0xFFF2B705), const Color(0xFFE53935), const Color(0xFF43A047)][(row + col) % 3];
        canvas.drawRect(
          Rect.fromLTWH(window.left + window.width * (.08 + col * .30), window.top + window.height * (.12 + row * .45),
              window.width * .22, window.height * .32),
          Paint()..color = c,
        );
      }
    }
  }
}
