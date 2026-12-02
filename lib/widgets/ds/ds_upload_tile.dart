import 'dart:io';
import 'dart:ui' as ui;

import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Upload slot of the redesign: a soft brand tile with a dashed brand outline, an icon, the [hint] and an
/// outlined "Upload" pill; once a file is picked it previews it (image `contain` on the page grey so
/// nothing is cropped, or a PDF / video / file chip) with a 48dp remove button.
///
/// ```dart
/// DsUploadTile(
///   hint: l10n.uploadStoreLogo,
///   icon: TablerIcons.photo_plus,
///   fileName: logoPath,                    // local path or http URL; null / empty = empty slot
///   onTap: () async => setState(() => logoPath = await ImagePickerUtils.pickMedia(context)),
///   onRemove: () => setState(() => logoPath = null),
/// )
/// ```
class DsUploadTile extends StatelessWidget {
  const DsUploadTile({
    super.key,
    required this.hint,
    this.icon,
    this.height = 150,
    this.onTap,
    this.onRemove,
    this.fileName,
    this.actionLabel,
    this.errorText,
  });

  final String hint;
  final IconData? icon;
  final double height;

  /// Opens the picker (only while the slot is empty).
  final VoidCallback? onTap;

  /// Shows the remove button on a filled slot.
  final VoidCallback? onRemove;

  /// Local path or http(s) URL of the picked file.
  final String? fileName;

  /// Label of the pill; defaults to the localised "Upload".
  final String? actionLabel;

  /// Shown under the tile in the error colour; the outline turns red.
  final String? errorText;

  bool get _hasFile => fileName != null && fileName!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final outline = hasError ? ds.error : (_hasFile ? ds.fieldBorder : ds.brandText);
    final tile = CustomPaint(
      foregroundPainter: DsDashedBorderPainter(color: outline, dashed: !_hasFile),
      child: ClipRRect(
        borderRadius: DsRadius.inputAll,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: _hasFile ? _preview(context, ds) : _placeholder(context, ds),
        ),
      ),
    );
    Widget content = tile;
    if (_hasFile && onRemove != null) {
      content = Stack(
        children: [
          tile,
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IconButton(
              tooltip: context.l10n.dsRemove,
              onPressed: onRemove,
              icon: Container(
                padding: const EdgeInsets.all(DsSpace.xs + 2),
                decoration: BoxDecoration(color: ds.textStrong.withValues(alpha: 0.72), shape: BoxShape.circle),
                child: Icon(Icons.close_rounded, size: 18, color: ds.isDark ? ds.bg : ds.surface),
              ),
            ),
          ),
        ],
      );
    }
    if (!hasError) return content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        content,
        Padding(
          padding: const EdgeInsets.only(top: DsSpace.xs + 2),
          child: Text(errorText!, style: DsText.caption(ds).copyWith(color: ds.error)),
        ),
      ],
    );
  }

  Widget _placeholder(BuildContext context, DsPalette ds) {
    final label = actionLabel ?? context.l10n.dsUpload;
    final iconCircle = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: ds.surface, shape: BoxShape.circle),
      child: Icon(icon ?? Icons.cloud_upload_outlined, color: ds.brandText, size: 22),
    );
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md, vertical: DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.pillAll,
        border: Border.all(color: ds.brandText),
      ),
      child: Text(label, style: DsText.pill(ds.brandText)),
    );
    // Stacked (circle, hint, pill) needs about 136dp; shorter slots put the three in one row.
    final stacked = height >= 136;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$hint, $label',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: ds.surfaceTint,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DsSpace.md),
            child: stacked
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      iconCircle,
                      const SizedBox(height: DsSpace.sm),
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        maxLines: height >= 160 ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: DsText.body(ds),
                      ),
                      const SizedBox(height: DsSpace.sm),
                      pill,
                    ],
                  )
                : Row(
                    children: [
                      iconCircle,
                      const SizedBox(width: DsSpace.md),
                      Expanded(
                        child: Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis, style: DsText.body(ds)),
                      ),
                      const SizedBox(width: DsSpace.sm),
                      pill,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _fileChip(DsPalette ds, IconData icon, Color iconColor) {
    return Container(
      color: ds.bg,
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: DsSpace.sm),
          Text(
            fileName!.split('/').last,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DsText.caption(ds),
          ),
        ],
      ),
    );
  }

  Widget _preview(BuildContext context, DsPalette ds) {
    final lower = fileName!.toLowerCase();
    final name = fileName!.split('/').last;
    if (lower.endsWith('.pdf')) {
      return Semantics(label: name, child: _fileChip(ds, Icons.picture_as_pdf_outlined, ds.error));
    }
    // Edit mode keeps existing media as http URLs (nothing is re-downloaded or re-uploaded).
    if (lower.startsWith('http')) {
      return Semantics(
        image: true,
        label: hint,
        child: ColoredBox(
          color: ds.bg,
          child: CachedNetworkImage(
            imageUrl: fileName!,
            fit: BoxFit.contain,
            memCacheWidth: 600,
            errorWidget: (context, url, error) => Icon(Icons.broken_image_outlined, color: ds.textMuted),
          ),
        ),
      );
    }
    final file = File(fileName!);
    if (file.existsSync()) {
      const videoExt = ['.mp4', '.mov', '.mkv', '.avi'];
      if (videoExt.any(lower.endsWith)) {
        return Semantics(label: name, child: _fileChip(ds, Icons.videocam_outlined, ds.text));
      }
      // contain on a neutral ground: the seller must see the FULL picked image (logo/banner/document).
      return Semantics(
        image: true,
        label: hint,
        child: ColoredBox(
          color: ds.bg,
          child: Image.file(file, fit: BoxFit.contain, cacheHeight: 400),
        ),
      );
    }
    return Semantics(label: name, child: _fileChip(ds, Icons.insert_drive_file_outlined, ds.text));
  }
}

/// Paints a rounded (radius 14) outline, dashed or solid, on top of its child.
class DsDashedBorderPainter extends CustomPainter {
  DsDashedBorderPainter({
    required this.color,
    this.dashed = true,
    this.strokeWidth = 1.5,
    this.dash = 6,
    this.gap = 4,
    this.radius = DsRadius.input,
  });

  final Color color;
  final bool dashed;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    if (!dashed) {
      canvas.drawRRect(rrect, paint);
      return;
    }
    final path = Path()..addRRect(rrect);
    final dashes = Path();
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        dashes.addPath(metric.extractPath(distance, distance + dash), Offset.zero);
        distance += dash + gap;
      }
    }
    canvas.drawPath(dashes, paint);
  }

  @override
  bool shouldRepaint(DsDashedBorderPainter old) =>
      old.color != color || old.dashed != dashed || old.strokeWidth != strokeWidth || old.radius != radius;
}
