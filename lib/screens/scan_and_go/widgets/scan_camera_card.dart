import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// The live QR scanner of Scan & Go (owner's design, 15 Dec 2026): the camera in a rounded white-framed
/// card with an orange corner frame, an animated scan line, the torch (bottom-left) and "scan from a photo"
/// (bottom-right).
///
/// The camera runs only while the card is really on screen: it stops when another tab or page covers it
/// ([TickerMode] off) or the app goes to the background, and starts again when it comes back. Camera
/// permission refused / no camera: a friendly message instead of the preview, with "Allow camera" (app
/// settings) when the permission was refused.
class ScanCameraCard extends StatefulWidget {
  const ScanCameraCard({
    super.key,
    required this.onCode,
    required this.onPickPhoto,
    this.size = 280,
  });

  /// A QR / barcode value read by the camera.
  final ValueChanged<String> onCode;

  /// "Scan from a photo": the caller picks the photo; [ScanCameraCard.analyzePhoto] reads it.
  final Future<void> Function(ScanCameraCardState card) onPickPhoto;

  final double size;

  /// Tests: replaces the camera preview (no platform camera in widget tests). Called with [onCode].
  @visibleForTesting
  static Widget Function(BuildContext context, ValueChanged<String> onCode)? debugCamera;

  @override
  State<ScanCameraCard> createState() => ScanCameraCardState();
}

class ScanCameraCardState extends State<ScanCameraCard> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  MobileScannerController? _controller;
  late final AnimationController _line;
  bool _visible = true;
  bool _resumed = true;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    if (ScanCameraCard.debugCamera == null) {
      _controller = MobileScannerController(
        autoStart: false,
        detectionSpeed: DetectionSpeed.normal,
        formats: const [BarcodeFormat.qrCode, BarcodeFormat.code128, BarcodeFormat.ean13, BarcodeFormat.dataMatrix],
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while another tab or a pushed page covers this one.
    _visible = TickerMode.of(context);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final controller = _controller;
    if (controller == null) return;
    final shouldRun = _visible && _resumed && mounted;
    if (shouldRun == _running) return;
    _running = shouldRun;
    // start() reports a refused permission through the controller's value (the error builder shows it).
    unawaited((shouldRun ? controller.start() : controller.stop()).catchError((_) {}));
  }

  /// Reads a QR from the photo at [path]; null when the photo holds none (or it cannot be read).
  Future<String?> analyzePhoto(String path) async {
    final controller = _controller;
    if (controller == null) return null;
    try {
      final capture = await controller.analyzeImage(path);
      for (final b in capture?.barcodes ?? const <Barcode>[]) {
        final value = b.rawValue;
        if (value != null && value.trim().isNotEmpty) return value;
      }
    } catch (_) {}
    return null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _line.dispose();
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    final camera = ScanCameraCard.debugCamera?.call(context, widget.onCode) ??
        MobileScanner(
          controller: controller,
          fit: BoxFit.cover,
          onDetect: (capture) {
            for (final b in capture.barcodes) {
              final value = b.rawValue;
              if (value != null && value.trim().isNotEmpty) {
                widget.onCode(value);
                return;
              }
            }
          },
          errorBuilder: (context, error, _) => _CameraProblem(
            denied: error.errorCode == MobileScannerErrorCode.permissionDenied,
          ),
          placeholderBuilder: (context, _) => const ColoredBox(color: Color(0xFF1F2430)),
        );

    return Container(
      width: widget.size,
      height: widget.size * 1.12,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: BorderRadius.circular(32),
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        boxShadow: ds.isDark
            ? null
            : const [BoxShadow(color: Color(0x1F312E81), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF1F2430)),
            camera,
            // Orange corner frame + the moving scan line (decorative).
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.fromLTRB(widget.size * 0.17, widget.size * 0.14, widget.size * 0.17, widget.size * 0.3),
                child: AnimatedBuilder(
                  animation: _line,
                  builder: (context, _) => CustomPaint(painter: _FramePainter(progress: _line.value)),
                ),
              ),
            ),
            PositionedDirectional(
              start: 14,
              bottom: 14,
              child: controller == null
                  ? _RoundButton(icon: TablerIcons.bulb, tooltip: l10n?.scanGoTorch ?? 'Torch', onTap: () {})
                  : ValueListenableBuilder<MobileScannerState>(
                      valueListenable: controller,
                      builder: (context, state, _) => _RoundButton(
                        icon: state.torchState == TorchState.on ? TablerIcons.bulb_filled : TablerIcons.bulb,
                        tooltip: l10n?.scanGoTorch ?? 'Torch',
                        selected: state.torchState == TorchState.on,
                        onTap: state.isRunning ? () => unawaited(controller.toggleTorch().catchError((_) {})) : null,
                      ),
                    ),
            ),
            PositionedDirectional(
              end: 14,
              bottom: 14,
              child: _RoundButton(
                icon: TablerIcons.photo,
                tooltip: l10n?.scanGoGallery ?? 'Scan from a photo',
                onTap: () => widget.onPickPhoto(this),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Camera refused / missing: what to do instead.
class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.denied});

  final bool denied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: const Color(0xFF1F2430),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(TablerIcons.camera_off, color: Colors.white, size: 36),
              const SizedBox(height: DsSpace.sm),
              Text(
                denied
                    ? (l10n?.scanGoCameraDenied ?? 'Allow camera access to scan shop QR codes')
                    : (l10n?.scanGoCameraUnavailable ?? 'Camera is not available. Enter the shop code instead.'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3),
              ),
              if (denied) ...[
                const SizedBox(height: DsSpace.md),
                FilledButton(
                  onPressed: () => unawaited(openAppSettings()),
                  style: FilledButton.styleFrom(backgroundColor: context.ds.brand, foregroundColor: Colors.white),
                  child: Text(l10n?.scanGoAllowCamera ?? 'Allow camera'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap, this.selected = false});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: selected,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: selected ? context.ds.brandAccent : Colors.black.withValues(alpha: 0.42),
          shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.5))),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Colors.white, size: 24)),
          ),
        ),
      ),
    );
  }
}

/// Four rounded orange corners and a glowing orange line that sweeps up and down between them.
class _FramePainter extends CustomPainter {
  _FramePainter({required this.progress});

  final double progress;

  static const Color _orange = Color(0xFFFF6A1F);

  @override
  void paint(Canvas canvas, Size size) {
    final arm = size.shortestSide * 0.22;
    const r = 18.0;
    final paint = Paint()
      ..color = _orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    Path corner(Offset a, Offset c, Offset b) => Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(c.dx + (a.dx - c.dx).sign * r, c.dy + (a.dy - c.dy).sign * r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + (b.dx - c.dx).sign * r, c.dy + (b.dy - c.dy).sign * r)
      ..lineTo(b.dx, b.dy);
    canvas.drawPath(corner(Offset(0, arm), Offset.zero, Offset(arm, 0)), paint);
    canvas.drawPath(corner(Offset(w - arm, 0), Offset(w, 0), Offset(w, arm)), paint);
    canvas.drawPath(corner(Offset(w, h - arm), Offset(w, h), Offset(w - arm, h)), paint);
    canvas.drawPath(corner(Offset(arm, h), Offset(0, h), Offset(0, h - arm)), paint);

    final y = h * (0.12 + 0.76 * progress);
    final rect = Rect.fromLTWH(6, y - 1.5, w - 12, 3);
    final glow = Paint()
      ..shader = const LinearGradient(colors: [Color(0x00FF6A1F), _orange, Color(0x00FF6A1F)]).createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRect(rect.inflate(1.5), glow);
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(colors: [Color(0x00FFB37A), Color(0xFFFFB37A), Color(0x00FFB37A)]).createShader(rect));
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.progress != progress;
}
