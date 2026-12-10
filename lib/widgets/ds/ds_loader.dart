import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Brand spinner (or a determinate ring with an optional percentage) on a soft brand track. Announced
/// as "Loading" (or the percentage) once.
///
/// ```dart
/// const Center(child: DsLoader())                                  // page / list loading
/// DsLoader(size: 64, value: progress, showPercentage: true)        // upload / compress progress
/// DsLoader(size: 20, color: context.ds.onBrand)                    // inside a filled button
/// ```
class DsLoader extends StatelessWidget {
  const DsLoader({
    super.key,
    this.size = 40,
    this.strokeWidth,
    this.value,
    this.showPercentage = false,
    this.color,
    this.label,
  });

  final double size;

  /// Defaults to about a tenth of [size] (3-5dp).
  final double? strokeWidth;

  /// 0..1 for a determinate ring; null spins.
  final double? value;

  /// Shows "42%" in the middle of a determinate ring.
  final bool showPercentage;

  /// Ring colour; defaults to [DsPalette.brandText] (AA on page, card and dark surfaces).
  final Color? color;

  /// Line under the ring ("Uploading photo…").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final ringColor = color ?? ds.brandText;
    final stroke = strokeWidth ?? (size / 10).clamp(2.0, 5.0);
    final percent = value == null ? null : (value!.clamp(0.0, 1.0) * 100).round();
    final ring = SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: size,
            child: CircularProgressIndicator(
              value: value?.clamp(0.0, 1.0),
              strokeWidth: stroke,
              color: ringColor,
              backgroundColor: color == null ? ds.brandSoft : ringColor.withValues(alpha: 0.2),
              strokeCap: StrokeCap.round,
            ),
          ),
          if (showPercentage && percent != null)
            Text(
              '$percent%',
              style: DsText.caption(ds).copyWith(
                fontSize: (size * 0.22).clamp(10.0, 18.0),
                fontWeight: FontWeight.w700,
                color: ds.textStrong,
              ),
            ),
        ],
      ),
    );
    return Semantics(
      label: label ?? context.l10n.loading,
      value: percent == null ? null : '$percent%',
      liveRegion: true,
      excludeSemantics: true,
      child: label == null
          ? ring
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ring,
                const SizedBox(height: DsSpace.md),
                Text(label!, textAlign: TextAlign.center, style: DsText.body(ds)),
              ],
            ),
    );
  }
}

/// White rounded box with a [DsLoader] for blocking work (saving, compressing). Shown by
/// [showDsLoadingDialog]; close it with `Navigator.pop(context)` like the old loading dialog.
class DsLoadingBox extends StatelessWidget {
  const DsLoadingBox({super.key, this.label, this.value, this.showPercentage = false, this.labelListenable});

  final String? label;
  final double? value;
  final bool showPercentage;

  /// Optional live label (e.g. "Pass 2 of 3"); overrides [label] while non-null.
  final ValueListenable<String?>? labelListenable;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    Widget loader(String? text) => DsLoader(size: 56, value: value, showPercentage: showPercentage, label: text);
    return Center(
      child: Material(
        color: ds.surface,
        borderRadius: DsRadius.dialogAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 120, maxWidth: 280),
          child: Padding(
            padding: const EdgeInsets.all(DsSpace.xxl),
            child: labelListenable == null
                ? loader(label)
                : ValueListenableBuilder<String?>(
                    valueListenable: labelListenable!,
                    builder: (context, live, _) => loader(live ?? label),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Blocking loading dialog (not dismissible, back button disabled). Pop it when the work is done.
///
/// ```dart
/// showDsLoadingDialog(context, label: l10n.loading);
/// await save();
/// if (context.mounted) Navigator.pop(context);
/// ```
Future<void> showDsLoadingDialog(BuildContext context, {String? label}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(canPop: false, child: DsLoadingBox(label: label)),
  );
}
