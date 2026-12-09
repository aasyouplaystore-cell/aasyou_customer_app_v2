import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/auth/widgets/auth_widgets.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// AasYou 2.0 onboarding: four slides that explain how shopping works for a customer (nearby shops,
/// delivery or pickup, offers and wallet, live tracking).
///
/// Every illustration is built from widgets in the app's own style (cards, pills, the order timeline), so
/// it follows the light / dark theme and costs no picture assets. Skip, the dots and the primary button
/// stay at fixed places; the slides themselves scroll if the text is very large.
class IntroductionPage extends StatefulWidget {
  const IntroductionPage({super.key});

  @override
  State<IntroductionPage> createState() => _IntroductionPageState();
}

class _IntroductionPageState extends State<IntroductionPage> {
  static const int _pageCount = 4;

  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (index != _currentIndex) setState(() => _currentIndex = index);
  }

  void _advance() {
    if (_currentIndex < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    Global.setIsFirstTime(false);
    if (Global.userData?.token.isNotEmpty ?? false) {
      GoRouter.of(context).pushReplacement(AppRoutes.home);
    } else {
      GoRouter.of(context).pushReplacement(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final pages = <_IntroPage>[
      _IntroPage(l10n.b6IntroShopsTitle, l10n.b6IntroShopsBody, const _ShopsArt()),
      _IntroPage(l10n.b6IntroFastTitle, l10n.b6IntroFastBody, const _FastArt()),
      _IntroPage(l10n.b6IntroOffersTitle, l10n.b6IntroOffersBody, const _OffersArt()),
      _IntroPage(l10n.b6IntroTrackTitle, l10n.b6IntroTrackBody, const _TrackArt()),
    ];
    final isLast = _currentIndex == _pageCount - 1;

    return Scaffold(
      backgroundColor: ds.surface,
      body: SafeArea(
        child: DsContent(
          // Landscape tablet: a wider stage (illustration beside the text); elsewhere 600 as before.
          maxWidth: _introSideBySide(context) ? 1000 : DsSize.maxContentWidth,
          child: Column(
            children: [
              // Brand + skip
              Padding(
                padding: const EdgeInsets.fromLTRB(DsSpace.xxl, DsSpace.sm, DsSpace.sm, 0),
                child: Row(
                  children: [
                    const AuthLogo(height: 30),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: isLast ? 0 : 1,
                      duration: DsMotion.normal,
                      child: IgnorePointer(
                        ignoring: isLast,
                        child: TextButton(
                          onPressed: _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: ds.textMuted,
                            minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
                          ),
                          child: Text(l10n.skip, style: DsText.button),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, i) => _IntroPageView(page: pages[i]),
                ),
              ),
              // Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pageCount, (i) {
                  final active = i == _currentIndex;
                  return AnimatedContainer(
                    duration: DsMotion.normal,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? ds.brand : ds.divider,
                      borderRadius: DsRadius.pillAll,
                    ),
                  );
                }),
              ),
              const SizedBox(height: DsSpace.xxl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
                child: DsContent(
                  maxWidth: _introSideBySide(context) ? 420 : double.infinity,
                  child: DsButton(
                    height: 52,
                    label: isLast ? l10n.startShopping : l10n.next,
                    onPressed: _advance,
                  ),
                ),
              ),
              const SizedBox(height: DsSpace.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

/// Illustration beside the text only on a landscape expanded tablet (1280x800, 1366x1024). A 1024x1366
/// portrait tablet is also "expanded" by width, but side by side there left half the screen empty, so it
/// stacks like the 800x1280 portrait (tablet audit). Phones always stack.
bool _introSideBySide(BuildContext context) =>
    context.isExpanded && MediaQuery.orientationOf(context) == Orientation.landscape;

class _IntroPage {
  final String title;
  final String body;
  final Widget art;
  const _IntroPage(this.title, this.body, this.art);
}

class _IntroPageView extends StatelessWidget {
  final _IntroPage page;
  const _IntroPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return LayoutBuilder(
      builder: (context, box) {
        if (_introSideBySide(context)) return _buildSideBySide(context, box);
        final artHeight = (box.maxHeight * 0.56).clamp(200.0, 380.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Soft brand stage behind the illustration.
                Container(
                  height: artHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [ds.surfaceTint, ds.isDark ? ds.bg : ds.surface],
                    ),
                    borderRadius: BorderRadius.circular(DsRadius.sheet + 4),
                  ),
                  padding: const EdgeInsets.all(DsSpace.lg),
                  child: ExcludeSemantics(
                    child: Center(child: FittedBox(fit: BoxFit.contain, child: page.art)),
                  ),
                ),
                const SizedBox(height: DsSpace.xxl + DsSpace.sm),
                Semantics(
                  header: true,
                  child: Text(
                    page.title,
                    style: DsText.stat(ds).copyWith(fontSize: 24, height: 1.2),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: DsSpace.md),
                Text(
                  page.body,
                  style: DsText.body(ds).copyWith(color: ds.textMuted, height: 1.5, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: DsSpace.lg),
              ],
            ),
          ),
        );
      },
    );
  }
}


extension on _IntroPageView {
  /// Landscape tablet: the illustration stage on the left, title and text on the right.
  Widget _buildSideBySide(BuildContext context, BoxConstraints box) {
    final ds = context.ds;
    final artHeight = (box.maxHeight * 0.85).clamp(220.0, 440.0);
    return Padding(
      key: const Key('intro-side-by-side'),
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: artHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ds.surfaceTint, ds.isDark ? ds.bg : ds.surface],
                ),
                borderRadius: BorderRadius.circular(DsRadius.sheet + 4),
              ),
              padding: const EdgeInsets.all(DsSpace.lg),
              child: ExcludeSemantics(
                child: Center(child: FittedBox(fit: BoxFit.contain, child: page.art)),
              ),
            ),
          ),
          const SizedBox(width: DsSpace.xxl + DsSpace.sm),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      page.title,
                      style: DsText.stat(ds).copyWith(fontSize: 28, height: 1.2),
                    ),
                  ),
                  const SizedBox(height: DsSpace.md),
                  Text(
                    page.body,
                    style: DsText.body(ds).copyWith(color: ds.textMuted, height: 1.5, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Illustrations (fixed design size; the stage scales them down to fit).
// ---------------------------------------------------------------------------

/// A white floating card used by every illustration.
class _ArtCard extends StatelessWidget {
  final Widget child;
  final double width;
  final EdgeInsets padding;
  const _ArtCard({required this.child, required this.width, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: BorderRadius.circular(DsRadius.card),
        border: ds.isDark ? Border.all(color: ds.divider) : null,
        boxShadow: ds.isDark ? const [] : DsShadow.floating(ds),
      ),
      child: child,
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  const _Badge({required this.icon, required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(label, style: DsText.pill(fg)),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color bg;
  final Color fg;
  const _IconBubble({required this.icon, required this.bg, required this.fg, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

/// A small store card of slide 1: picture tile, CAPS name, rating pill, distance and ETA.
class _StoreRow extends StatelessWidget {
  final IconData icon;
  final String name;
  final double rating;
  final String distance;
  final String eta;
  const _StoreRow({
    required this.icon,
    required this.name,
    required this.rating,
    required this.distance,
    required this.eta,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
          child: Icon(icon, size: 26, color: ds.brandText),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds).copyWith(fontSize: 14)),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.circle, size: 8, color: ds.success),
                  const SizedBox(width: 3),
                  Text(l10n.b6IntroOpen, style: DsText.pill(ds.success).copyWith(fontSize: 11)),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  DsRating(rating: rating, pill: true),
                  const SizedBox(width: 6),
                  Text(distance, style: DsText.caption(ds)),
                  const SizedBox(width: 6),
                  DsEtaChip(label: eta),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Slide 1: the "deliver to" address and a couple of nearby stores.
class _ShopsArt extends StatelessWidget {
  const _ShopsArt();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 310,
      height: 262,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: _ArtCard(
              width: 196,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  _IconBubble(icon: Icons.location_on_rounded, size: 34, bg: ds.brandSoft, fg: ds.brandText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.b6IntroDeliverTo, style: DsText.caption(ds)),
                        Text('C-Scheme, Jaipur', maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds).copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            top: 78,
            left: 0,
            child: _ArtCard(
              width: 310,
              child: _StoreRow(
                icon: Icons.storefront_rounded,
                name: 'SHARMA KIRANA',
                rating: 4.6,
                distance: '0.8 km',
                eta: '12 min',
              ),
            ),
          ),
          const Positioned(
            top: 168,
            left: 0,
            child: _ArtCard(
              width: 310,
              child: _StoreRow(
                icon: Icons.eco_rounded,
                name: 'FRESH MANDI',
                rating: 4.4,
                distance: '1.2 km',
                eta: '18 min',
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 0,
            child: _Badge(icon: Icons.near_me_rounded, label: l10n.b6IntroNearby, bg: ds.brand, fg: ds.onBrand),
          ),
        ],
      ),
    );
  }
}

/// Slide 2: Delivery / Pickup switch and a rider on the way.
class _FastArt extends StatelessWidget {
  const _FastArt();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;

    Widget segment(String label, IconData icon, bool selected) => Expanded(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: selected ? ds.brand : Colors.transparent,
              borderRadius: DsRadius.pillAll,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? ds.onBrand : ds.textMuted),
                const SizedBox(width: 6),
                Text(label, style: DsText.button.copyWith(fontSize: 13.5, color: selected ? ds.onBrand : ds.text)),
              ],
            ),
          ),
        );

    return SizedBox(
      width: 300,
      height: 236,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 10,
            child: _ArtCard(
              width: 280,
              padding: const EdgeInsets.all(6),
              child: Container(
                decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.pillAll),
                padding: const EdgeInsets.all(3),
                child: Row(
                  children: [
                    segment(l10n.b6IntroDelivery, Icons.delivery_dining_rounded, true),
                    segment(l10n.b6IntroPickup, Icons.shopping_bag_outlined, false),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 76,
            left: 0,
            child: _ArtCard(
              width: 300,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              child: Column(
                children: [
                  SizedBox(
                    height: 52,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Align(
                              alignment: Alignment.center,
                              child: Row(
                                children: [
                                  for (var i = 0; i < 18; i++)
                                    Expanded(
                                      child: Center(
                                        child: Container(
                                          width: 6,
                                          height: 3,
                                          decoration: BoxDecoration(
                                            color: i < 10 ? ds.brand : ds.divider,
                                            borderRadius: DsRadius.pillAll,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _IconBubble(icon: Icons.storefront_rounded, size: 44, bg: ds.brandSoft, fg: ds.brandText),
                        ),
                        Align(
                          alignment: const Alignment(0.15, 0),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(color: ds.surface, shape: BoxShape.circle, boxShadow: DsShadow.floating(ds)),
                            child: _IconBubble(icon: Icons.two_wheeler_rounded, size: 38, bg: ds.brand, fg: ds.onBrand),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: _IconBubble(icon: Icons.home_rounded, size: 44, bg: ds.successSoft, fg: ds.success),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.b6IntroRiderOnWay,
                          style: DsText.body(ds).copyWith(fontWeight: FontWeight.w600, color: ds.textStrong),
                        ),
                      ),
                      const DsEtaChip(label: '12 min'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: DsRadius.pillAll,
                    child: LinearProgressIndicator(
                      value: 0.58,
                      minHeight: 6,
                      backgroundColor: ds.divider,
                      color: ds.brand,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 3: a coupon ticket, the wallet and the savings.
class _OffersArt extends StatelessWidget {
  const _OffersArt();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 300,
      height: 250,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: _ArtCard(
              width: 300,
              padding: EdgeInsets.zero,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 70,
                      decoration: BoxDecoration(
                        color: ds.brand,
                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(DsRadius.card)),
                      ),
                      child: Icon(Icons.percent_rounded, size: 32, color: ds.onBrand),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.b6IntroCouponTitle, style: DsText.stat(ds)),
                            const SizedBox(height: 2),
                            Text(l10n.b6IntroCouponBody, style: DsText.caption(ds)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: ds.brandText),
                                    borderRadius: DsRadius.tileAll,
                                  ),
                                  child: Text('WELCOME50', style: DsText.pill(ds.brandText).copyWith(letterSpacing: 0.6)),
                                ),
                                const Spacer(),
                                Container(
                                  height: 34,
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: ds.brand, borderRadius: DsRadius.pillAll),
                                  child: Text(l10n.b6IntroApply, style: DsText.button.copyWith(fontSize: 13, color: ds.onBrand)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 128,
            left: 28,
            child: _ArtCard(
              width: 244,
              child: Row(
                children: [
                  _IconBubble(icon: Icons.account_balance_wallet_rounded, size: 44, bg: ds.brandSoft, fg: ds.brandText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.b6IntroWallet, style: DsText.caption(ds)),
                        Text('₹1,250', style: DsText.stat(ds)),
                      ],
                    ),
                  ),
                  Icon(Icons.add_circle_rounded, size: 28, color: ds.brandText),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 4,
            left: 50,
            child: _Badge(icon: Icons.savings_rounded, label: l10n.b6IntroSaved, bg: ds.successSoft, fg: ds.success),
          ),
        ],
      ),
    );
  }
}

/// Slide 4: the order timeline and the rider card.
class _TrackArt extends StatelessWidget {
  const _TrackArt();

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 300,
      height: 250,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 20,
            child: _ArtCard(
              width: 260,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: DsOrderTimeline(
                steps: [
                  DsTimelineStep(title: l10n.b6IntroStepPlaced, state: DsStepState.done),
                  DsTimelineStep(title: l10n.b6IntroStepPacked, state: DsStepState.done),
                  DsTimelineStep(title: l10n.b6IntroStepOut, state: DsStepState.current),
                  DsTimelineStep(title: l10n.b6IntroStepDelivered),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: _ArtCard(
              width: 232,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  _IconBubble(icon: Icons.two_wheeler_rounded, size: 38, bg: ds.successSoft, fg: ds.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.b6IntroRiderOnWay,
                      style: DsText.body(ds).copyWith(fontWeight: FontWeight.w600, color: ds.textStrong),
                    ),
                  ),
                  const DsEtaChip(label: '8 min'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
