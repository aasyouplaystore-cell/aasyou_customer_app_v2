import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../config/global.dart';
import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../../home_page/widgets/sections/home_header_section.dart';
import '../model/shop_code.dart';
import '../repo/scan_and_go_repo.dart';
import '../widgets/scan_camera_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Scan & Go (owner's design, 15 Dec 2026), the bottom bar's centre tab: the home header, "Scan & Go",
/// a live shop-QR scanner, then Enter Shop Code / Find Nearby Shops / Scan History and a promo strip.
///
/// A scanned or typed code ([ShopCode]) is looked up with the store page's own endpoint and opens the
/// existing store page; every shop opened this way goes on the local scan history.
class ScanAndGoPage extends StatefulWidget {
  const ScanAndGoPage({super.key, this.repo = const ScanAndGoRepo()});

  final ScanAndGoRepo repo;

  @override
  State<ScanAndGoPage> createState() => _ScanAndGoPageState();
}

class _ScanAndGoPageState extends State<ScanAndGoPage> {
  bool _busy = false;
  String? _lastCameraValue;
  DateTime _lastCameraAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// The same QR stays in front of the camera: read it once per this long.
  static const Duration _repeatGap = Duration(seconds: 4);

  void _toast(String message) {
    if (!mounted) return;
    ToastManager.show(context: context, message: message, type: ToastType.error);
  }

  void _onCameraCode(String value) {
    final now = DateTime.now();
    if (value == _lastCameraValue && now.difference(_lastCameraAt) < _repeatGap) return;
    _lastCameraValue = value;
    _lastCameraAt = now;
    unawaited(_open(value));
  }

  /// Opens the shop [raw] points at, or says why not.
  Future<void> _open(String raw) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final code = ShopCode.parse(raw);
    if (code == null) {
      _toast(l10n?.scanGoUnknownCode ?? 'This is not an AasYou shop QR code.');
      return;
    }
    final slug = code.slug;
    final storeId = code.storeId;
    if (slug == null && storeId == null) {
      _toast(l10n?.scanGoUnknownCode ?? 'This is not an AasYou shop QR code.');
      return;
    }
    setState(() => _busy = true);
    unawaited(HapticFeedback.selectionClick());
    // A slug opens the store page as it always did; a shop code (AY1023 / st1023 / 1023) is resolved by id.
    final result = slug != null ? await widget.repo.lookup(slug) : await widget.repo.lookupById(storeId!);
    if (!mounted) return;
    setState(() => _busy = false);
    final store = result.store;
    if (store == null) {
      _toast(result.failure == ShopLookupFailure.offline
          ? (l10n?.noInternetConnection ?? 'No internet connection')
          : (l10n?.scanGoShopNotFound ?? 'Shop not found. Check the code and try again.'));
      return;
    }
    unawaited(ScanHistoryStore.add(store));
    GoRouter.of(context).push(
      AppRoutes.nearbyStoreDetails,
      extra: {'store-slug': store.slug, 'store-name': store.name ?? ''},
    );
  }

  Future<void> _pickPhoto(ScanCameraCardState card) async {
    final l10n = AppLocalizations.of(context);
    XFile? photo;
    try {
      photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    } catch (_) {
      photo = null;
    }
    if (photo == null || !mounted) return;
    final value = await card.analyzePhoto(photo.path);
    if (!mounted) return;
    if (value == null) {
      _toast(l10n?.scanGoNoCodeInPhoto ?? 'No QR code found in this photo.');
      return;
    }
    await _open(value);
  }

  Future<void> _enterCode() async {
    final code = await showDialog<String>(context: context, builder: (_) => const _ShopCodeDialog());
    if (code != null && code.trim().isNotEmpty && mounted) await _open(code);
  }

  void _nearby() {
    // The Stores tab when inside the bottom-bar shell; the page itself otherwise.
    final shell = StatefulNavigationShell.maybeOf(context);
    if (shell != null) {
      shell.goBranch(2);
    } else {
      GoRouter.of(context).push(AppRoutes.nearbyStores);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: homePageBackground(ds),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (ds.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: Stack(
          children: [
            const Positioned.fill(child: _BackgroundWash()),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth;
                // About two thirds of a phone's width; on a short landscape screen no taller than ~half of it.
                final maxByHeight = constraints.maxHeight.isFinite ? constraints.maxHeight * 0.42 : 340.0;
                final cardSize = (width * 0.68).clamp(240.0, maxByHeight.clamp(240.0, 340.0)).toDouble();
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          HomeHeader(onLocationChanged: (_) {}, showNotifications: Global.userData != null),
                          const SizedBox(height: DsSpace.md),
                          const _TitleBlock(),
                          const SizedBox(height: DsSpace.lg),
                          Center(
                            child: ScanCameraCard(size: cardSize, onCode: _onCameraCode, onPickPhoto: _pickPhoto),
                          ),
                          const SizedBox(height: DsSpace.md),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
                            child: _busy
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2.4, color: ds.brand),
                                      ),
                                      const SizedBox(width: DsSpace.sm),
                                      Text(l10n?.scanGoFinding ?? 'Finding the shop…',
                                          style: DsText.body(ds).copyWith(fontWeight: FontWeight.w600)),
                                    ],
                                  )
                                : Text(
                                    l10n?.scanGoCaption ??
                                        'Scan a shop QR code to instantly view the store, products and offers',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 14.5, color: ds.text, height: 1.4),
                                  ),
                          ),
                          const SizedBox(height: DsSpace.lg),
                          _OrDivider(label: l10n?.scanGoOr ?? 'OR'),
                          const SizedBox(height: DsSpace.lg),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _ActionCard(
                                      index: 0,
                                      icon: TablerIcons.qrcode,
                                      title: l10n?.scanGoEnterCode ?? 'Enter Shop Code',
                                      subtitle: l10n?.scanGoEnterCodeSub ?? 'Use shop code to visit store',
                                      onTap: _enterCode,
                                    ),
                                  ),
                                  const SizedBox(width: DsSpace.sm),
                                  Expanded(
                                    child: _ActionCard(
                                      index: 1,
                                      icon: TablerIcons.map_pin,
                                      title: l10n?.scanGoNearby ?? 'Find Nearby Shops',
                                      subtitle: l10n?.scanGoNearbySub ?? 'Explore shops around you',
                                      onTap: _nearby,
                                    ),
                                  ),
                                  const SizedBox(width: DsSpace.sm),
                                  Expanded(
                                    child: _ActionCard(
                                      index: 2,
                                      icon: TablerIcons.history,
                                      title: l10n?.scanGoHistory ?? 'Scan History',
                                      subtitle: l10n?.scanGoHistorySub ?? 'View your recent scans',
                                      onTap: () => GoRouter.of(context).push(AppRoutes.scanHistory),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: DsSpace.lg),
                          const _PromoStrip(),
                          const SizedBox(height: DsSpace.xxl),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft lavender / peach shapes behind the top of the page (light mode only).
class _BackgroundWash extends StatelessWidget {
  const _BackgroundWash();

  @override
  Widget build(BuildContext context) {
    if (context.ds.isDark) return const SizedBox.shrink();
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: -120,
            top: 150,
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x1A8B5CF6)),
            ),
          ),
          Positioned(
            right: -100,
            top: 220,
            child: Container(
              width: 240,
              height: 240,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x14FF6A1F)),
            ),
          ),
        ],
      ),
    );
  }
}

/// QR mark, "Scan & Go" and the subtitle, with a phone-with-QR and a shop accent on either side.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final navy = ds.isDark ? ds.textStrong : const Color(0xFF1E1B4B);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ExcludeSemantics(child: _Accent(icon: TablerIcons.device_mobile, badge: TablerIcons.qrcode)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(TablerIcons.scan, size: 64, color: ds.brandAccent),
                        Icon(TablerIcons.qrcode, size: 30, color: navy),
                      ],
                    ),
                  ),
                ),
                Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: 'Scan & ', style: TextStyle(color: navy)),
                        TextSpan(text: 'Go', style: TextStyle(color: ds.brandAccent)),
                      ]),
                      style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.scanGoSubtitle ?? 'Scan QR, Visit Shop, Shop & Save Time',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: ds.text, height: 1.3),
                ),
              ],
            ),
          ),
          const ExcludeSemantics(child: _Accent(icon: TablerIcons.building_store, badge: TablerIcons.map_pin)),
        ],
      ),
    );
  }
}

/// A soft circle with a line icon and a small orange badge (decorative).
class _Accent extends StatelessWidget {
  const _Accent({required this.icon, required this.badge});

  final IconData icon;
  final IconData badge;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ds.isDark ? ds.surfaceMuted : const Color(0xFFEDE9FE),
            ),
            child: Icon(icon, size: 30, color: ds.isDark ? ds.textStrong : const Color(0xFF6D28D9)),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ds.brandAccent,
                border: Border.all(color: ds.surface, width: 2),
              ),
              child: Icon(badge, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
      child: Row(
        children: [
          Expanded(child: Divider(color: ds.divider, thickness: 1)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: ds.surface,
              borderRadius: DsRadius.pillAll,
              border: Border.all(color: ds.divider),
            ),
            child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ds.textMuted)),
          ),
          Expanded(child: Divider(color: ds.divider, thickness: 1)),
        ],
      ),
    );
  }
}

/// One of the three cards under "OR": icon, bold title, muted subtitle and a ›, on its own pastel.
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int index;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    const lights = [Color(0xFFFFEFE6), Color(0xFFF1ECFE), Color(0xFFE8F7EC)];
    const darks = [Color(0xFF3A2416), Color(0xFF231A3A), Color(0xFF12261A)];
    const inksLight = [Color(0xFFE2540F), Color(0xFF7E22CE), Color(0xFF15803D)];
    const inksDark = [Color(0xFFFB923C), Color(0xFFC4B5FD), Color(0xFF4ADE80)];
    final bg = (ds.isDark ? darks : lights)[index];
    final ink = (ds.isDark ? inksDark : inksLight)[index];
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: ds.isDark ? ds.divider : Colors.white, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.md, DsSpace.md, DsSpace.xs, DsSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30, color: ink),
                const SizedBox(height: DsSpace.sm),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: ds.textStrong,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: ds.textMuted, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                      Icon(isLtr ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                          color: ds.textStrong, size: 22),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Scan • Shop • Save — A faster & smarter way to shop locally".
class _PromoStrip extends StatelessWidget {
  const _PromoStrip();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final navy = ds.isDark ? ds.textStrong : const Color(0xFF1E1B4B);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
      child: Container(
        padding: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.md, DsSpace.lg, DsSpace.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: ds.isDark
              ? null
              : const LinearGradient(colors: [Color(0xFFFFF4EC), Color(0xFFFFE4D4)]),
          color: ds.isDark ? ds.surface : null,
          border: Border.all(color: ds.isDark ? ds.divider : Colors.white, width: 1.5),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: 64,
                height: 56,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 2,
                      child: Icon(TablerIcons.basket, size: 44, color: ds.brandAccent),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: ds.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF7E22CE), width: 1.5),
                        ),
                        child: Icon(TablerIcons.qrcode, size: 18, color: ds.isDark ? ds.textStrong : const Color(0xFF7E22CE)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n?.scanGoPromoTitle ?? 'Scan • Shop • Save',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        color: navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n?.scanGoPromoSub ?? 'A faster & smarter way to shop locally',
                    style: TextStyle(fontSize: 13, color: ds.text, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Enter Shop Code": a text field; returns the typed code.
class _ShopCodeDialog extends StatefulWidget {
  const _ShopCodeDialog();

  @override
  State<_ShopCodeDialog> createState() => _ShopCodeDialogState();
}

class _ShopCodeDialogState extends State<_ShopCodeDialog> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_text.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n?.scanGoEnterCode ?? 'Enter Shop Code'),
      content: TextField(
        controller: _text,
        autofocus: true,
        textInputAction: TextInputAction.go,
        autocorrect: false,
        maxLength: 200,
        decoration: InputDecoration(
          hintText: l10n?.scanGoCodeHint ?? 'Shop code, e.g. AY1023',
          counterText: '',
          prefixIcon: const Icon(TablerIcons.qrcode),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n?.cancel ?? 'Cancel')),
        FilledButton(onPressed: _submit, child: Text(l10n?.scanGoOpenShop ?? 'Open shop')),
      ],
    );
  }
}

/// The orange "Scan & Go" circle: a scan icon and, with [showLabel], the label inside (the bottom bar's
/// centre button). Decorative here; the bottom bar wraps it in its own button.
class ScanAndGoBadge extends StatelessWidget {
  const ScanAndGoBadge({super.key, this.size = 66, this.showLabel = true, this.label, this.selected = false});

  final double size;
  final bool showLabel;

  /// Defaults to the localised "Scan & Go".
  final String? label;

  /// The Scan & Go tab is open: a brand ring around the circle.
  final bool selected;

  /// Light top-left to the filled brand orange bottom-right (white text stays readable on the lower half).
  static const LinearGradient gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7A2F), Color(0xFFE2540F), Color(0xFFC2410C)],
  );

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final text = label ?? AppLocalizations.of(context)?.navScanAndGo ?? 'Scan & Go';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        border: Border.all(color: selected ? ds.brandSoft : ds.surface, width: size * 0.06),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE2540F).withValues(alpha: ds.isDark ? 0.25 : (selected ? 0.5 : 0.35)),
            blurRadius: selected ? 18 : 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: showLabel
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.08),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(TablerIcons.scan, color: Colors.white, size: size * 0.36),
                    const SizedBox(height: 1),
                    Text(
                      text,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Icon(TablerIcons.scan, color: Colors.white, size: size * 0.46),
    );
  }
}
