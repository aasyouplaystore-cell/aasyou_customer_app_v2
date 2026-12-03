import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_sheet.dart';
import 'package:flutter/material.dart';

/// Round white close button that floats above a tall bottom sheet (filter, sort): 48dp tap target,
/// 40dp circle, soft shadow, announced as "Close". The sheet's own surface starts below it.
///
/// ```dart
/// showModalBottomSheet(
///   backgroundColor: Colors.transparent,
///   isScrollControlled: true,
///   builder: (context) => Column(mainAxisSize: MainAxisSize.min, children: [
///     const DsFloatingCloseButton(),
///     Expanded(child: sheetBody),
///   ]),
/// );
/// ```
/// Inside the tablet dialog frame (`showDsDialogSheet`) it renders nothing: open that with `showClose: true`.
class DsFloatingCloseButton extends StatelessWidget {
  const DsFloatingCloseButton({super.key, this.onPressed});

  /// Defaults to popping the sheet.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (DsSheetScope.inDialogOf(context)) return const SizedBox.shrink();
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.xl),
      child: Tooltip(
        message: MaterialLocalizations.of(context).closeButtonTooltip,
        child: InkResponse(
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          radius: 28,
          child: SizedBox(
            width: DsSize.tapTarget,
            height: DsSize.tapTarget,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: ds.surface, shape: BoxShape.circle, boxShadow: DsShadow.card(ds)),
                child: Icon(Icons.close_rounded, size: 22, color: ds.textStrong),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
