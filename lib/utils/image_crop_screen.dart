import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Where the crop frame lands on the source image, and how big the result is.
///
/// Pulled out of the widget because this is the part that can actually be
/// wrong — invert the portrait ratio, forget the pan offset, or upscale a
/// small photo, and the upload is the wrong shape. Rasterising it afterwards
/// is Flutter's job. Keeping it pure also makes it testable: `Picture.toImage`
/// never completes inside a widget test's fake async zone, so a test that goes
/// through the full widget hangs instead of failing.
class CropGeometry {
  const CropGeometry({
    required this.source,
    required this.outputWidth,
    required this.outputHeight,
  });

  /// The rectangle of the SOURCE image that ends up inside the frame.
  final Rect source;

  final double outputWidth;
  final double outputHeight;

  /// Cap on the long edge, so a 50MP camera original does not become an
  /// enormous upload. Never upscales: a small source stays its own size.
  static const double maxEdge = 2000;

  static CropGeometry compute({
    required double imageWidth,
    required double imageHeight,
    required Size frame,
    required double scale,
    required Offset offset,
    required double aspectRatio,
  }) {
    // "Just covers the frame" times the customer's zoom.
    final base = math.max(frame.width / imageWidth, frame.height / imageHeight);
    final drawn = base * scale;

    final srcW = frame.width / drawn;
    final srcH = frame.height / drawn;
    // clamp() on a double is declared as returning num, hence toDouble().
    final srcX = ((imageWidth - srcW) / 2 - offset.dx / drawn)
        .clamp(0.0, math.max(0.0, imageWidth - srcW))
        .toDouble();
    final srcY = ((imageHeight - srcH) / 2 - offset.dy / drawn)
        .clamp(0.0, math.max(0.0, imageHeight - srcH))
        .toDouble();

    var outW = math.min(srcW, maxEdge);
    var outH = outW / aspectRatio;
    if (outH > maxEdge) {
      outH = maxEdge;
      outW = outH * aspectRatio;
    }

    return CropGeometry(
      source: Rect.fromLTWH(srcX, srcY, srcW, srcH),
      outputWidth: math.max(1.0, outW),
      outputHeight: math.max(1.0, outH),
    );
  }
}

/// Fixed-frame crop, the WhatsApp interaction: a frame the customer cannot
/// resize, a photo they drag and pinch behind it.
///
/// Deliberately has no corner handles, no rotation and no ratio switcher —
/// each of those lets a seller produce a shape the app cannot render,
/// which is the whole problem this removes. The ratio comes from where the
/// image is actually displayed (docs/IMAGE-CROP-SYSTEM-PLAN.md).
///
/// Written rather than taken from a package: `image_cropper` wraps native
/// uCrop/TOCropViewController, which means per-app Android and iOS
/// configuration in three repos and a native editor whose UI is exactly the
/// free-form one we do not want. This is ~200 lines of Flutter with no new
/// dependency and identical behaviour on both platforms.
///
/// Returns the path of a cropped temp file, or null if the customer backs out.
class ImageCropScreen extends StatefulWidget {
  const ImageCropScreen({
    super.key,
    required this.imagePath,
    required this.aspectRatio,
    this.circleGuide = false,
    this.title,
    this.maxBytes,
  });

  final String imagePath;

  /// width / height. 1 square, 2 twice as wide as tall, 0.8 the 4:5 portrait.
  final double aspectRatio;

  /// Draw the avatar mask on top. Logos and profile photos are cropped twice —
  /// once here, once by the circular frame they are rendered in — and the
  /// seller has to be able to see the second crop while framing the first.
  final bool circleGuide;

  final String? title;

  /// Refuse to hand back a file larger than this. The crop is re-encoded at a
  /// smaller size until it fits, because the server caps uploads (1 MB for a
  /// store logo or banner, 2 MB for a profile photo) and a rejected upload
  /// loses the crop the user just made.
  final int? maxBytes;

  static Future<String?> push(
    BuildContext context, {
    required String imagePath,
    required double aspectRatio,
    bool circleGuide = false,
    String? title,
    int? maxBytes,
  }) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ImageCropScreen(
          imagePath: imagePath,
          aspectRatio: aspectRatio,
          circleGuide: circleGuide,
          title: title,
          maxBytes: maxBytes,
        ),
      ),
    );
  }

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  ui.Image? _image;
  bool _failed = false;
  bool _working = false;

  // scale is a multiplier on "just covers the frame", so the frame can never
  // show empty space however the seller drags.
  double _scale = 1;
  double _startScale = 1;
  Offset _offset = Offset.zero;
  Offset _startOffset = Offset.zero;
  Offset _startFocal = Offset.zero;

  Size _frame = Size.zero;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      final decoded = await decodeImageFromList(bytes);
      if (!mounted) return;
      setState(() => _image = decoded);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  double get _baseScale {
    final image = _image;
    if (image == null || _frame.isEmpty) return 1;
    return math.max(
      _frame.width / image.width,
      _frame.height / image.height,
    );
  }

  void _clamp() {
    final image = _image;
    if (image == null || _frame.isEmpty) return;
    final drawn = _baseScale * _scale;
    final maxX = math.max(0.0, (image.width * drawn - _frame.width) / 2);
    final maxY = math.max(0.0, (image.height * drawn - _frame.height) / 2);
    _offset = Offset(
      _offset.dx.clamp(-maxX, maxX),
      _offset.dy.clamp(-maxY, maxY),
    );
  }

  Future<void> _confirm() async {
    final image = _image;
    if (image == null || _frame.isEmpty || _working) return;
    setState(() => _working = true);

    try {
      final path = await _render(image);
      if (!mounted) return;
      Navigator.of(context).pop(path);
    } catch (_) {
      // Never trap the customer in the cropper: hand back the original and let
      // the (log-only) server rule notice the shape.
      if (!mounted) return;
      Navigator.of(context).pop(widget.imagePath);
    }
  }

  Future<String> _render(ui.Image image) async {
    final geometry = CropGeometry.compute(
      imageWidth: image.width.toDouble(),
      imageHeight: image.height.toDouble(),
      frame: _frame,
      scale: _scale,
      offset: _offset,
      aspectRatio: widget.aspectRatio,
    );

    final srcX = geometry.source.left;
    final srcY = geometry.source.top;
    final srcW = geometry.source.width;
    final srcH = geometry.source.height;
    final outW = geometry.outputWidth;
    final outH = geometry.outputHeight;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // White under the image: the encoder below writes PNG, but a source with
    // alpha drawn onto nothing would carry transparency into surfaces that
    // expect an opaque photo. Logos keep their alpha because they take the
    // untouched path in the picker.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, outW, outH),
      Paint()..color = Colors.white,
    );
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(srcX, srcY, srcW, srcH),
      Rect.fromLTWH(0, 0, outW, outH),
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();

    // A canvas can only be encoded to PNG here, and PNG is lossless — a cropped
    // photograph lands at several megabytes and the server rejects it (1 MB for
    // a store logo or banner, 2 MB for a profile photo). Shrink and re-encode
    // until it fits rather than handing back an upload that is certain to fail.
    var targetW = outW.round();
    var targetH = outH.round();
    ByteData? data;

    for (var attempt = 0; attempt < 4; attempt++) {
      final image = await picture.toImage(targetW, targetH);
      data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (data == null) break;
      if (widget.maxBytes == null || data.lengthInBytes <= widget.maxBytes!) break;
      if (targetW <= 256) break; // small enough that shrinking further is worse than the risk

      targetW = (targetW * 0.72).round();
      targetH = (targetH * 0.72).round();
    }

    picture.dispose();

    if (data == null) throw StateError('encode failed');

    // Write beside the source. The picker just created that file, so the
    // directory is known-writable, and this keeps the widget free of any
    // package dependency — it drops into all three apps unchanged (rider-app
    // does not carry path_provider at all).
    final dir = File(widget.imagePath).parent;
    final file = File(
      '${dir.path}/${DateTime.now().microsecondsSinceEpoch}_cropped.png',
    );
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF14181F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14181F),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        title: Text(widget.title ?? l10n?.cmnAdjustPhoto ?? 'Adjust photo'),
        actions: [
          // Brand "Done" pill (48dp tall, white label on the AA brand fill).
          Padding(
            padding: const EdgeInsets.only(right: DsSpace.md),
            child: FilledButton(
              onPressed: _working || _image == null ? null : _confirm,
              style: FilledButton.styleFrom(
                backgroundColor: DsPalette.light.brand,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white54,
                minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget - 8),
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.xl),
                shape: const StadiumBorder(),
              ),
              child: Text(
                l10n?.cmnDone ?? 'Done',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n?.cmnCouldntOpenPhoto ??
                      "Couldn't open this photo — try another one",
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _image == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        var w = constraints.maxWidth;
                        var h = w / widget.aspectRatio;
                        if (h > constraints.maxHeight) {
                          h = constraints.maxHeight;
                          w = h * widget.aspectRatio;
                        }
                        final next = Size(w, h);
                        if (next != _frame) {
                          _frame = next;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) setState(_clamp);
                          });
                        }

                        return GestureDetector(
                          onScaleStart: (details) {
                            _startScale = _scale;
                            _startOffset = _offset;
                            _startFocal = details.focalPoint;
                          },
                          onScaleUpdate: (details) {
                            setState(() {
                              _scale = (_startScale * details.scale).clamp(1.0, 5.0);
                              _offset = _startOffset +
                                  (details.focalPoint - _startFocal);
                              _clamp();
                            });
                          },
                          child: ClipRect(
                            child: SizedBox(
                              width: w,
                              height: h,
                              child: CustomPaint(
                                painter: _CropPainter(
                                  image: _image!,
                                  scale: _baseScale * _scale,
                                  offset: _offset,
                                  circleGuide: widget.circleGuide,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_size_select_small,
                          color: Colors.white54, size: 18),
                      Expanded(
                        child: Slider(
                          activeColor: DsPalette.dark.brandText,
                          inactiveColor: Colors.white24,
                          value: _scale,
                          min: 1,
                          max: 5,
                          onChanged: (value) => setState(() {
                            _scale = value;
                            _clamp();
                          }),
                        ),
                      ),
                      const Icon(Icons.photo_size_select_actual,
                          color: Colors.white54, size: 18),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Text(
                    l10n?.cmnCropHint ??
                        'Drag to move, pinch or use the slider to zoom.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter({
    required this.image,
    required this.scale,
    required this.offset,
    required this.circleGuide,
  });

  final ui.Image image;
  final double scale;
  final Offset offset;
  final bool circleGuide;

  @override
  void paint(Canvas canvas, Size size) {
    final drawnW = image.width * scale;
    final drawnH = image.height * scale;
    final dx = (size.width - drawnW) / 2 + offset.dx;
    final dy = (size.height - drawnH) / 2 + offset.dy;

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(dx, dy, drawnW, drawnH),
      Paint()..filterQuality = FilterQuality.medium,
    );

    final guide = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = size.width / 3 * i;
      final y = size.height / 3 * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), guide);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }

    if (circleGuide) {
      final radius = math.min(size.width, size.height) / 2;
      final mask = Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(size.width / 2, size.height / 2),
              radius: radius,
            ),
          ),
      );
      canvas.drawPath(mask, Paint()..color = Colors.black.withValues(alpha: 0.5));
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.image != image || old.scale != scale || old.offset != offset ||
      old.circleGuide != circleGuide;
}
