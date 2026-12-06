import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../../model/user_location/user_location_model.dart';
import '../../screens/home_page/widgets/sections/home_top_address_section.dart';
import '../../services/location/header_location.dart';
import 'empty_states_page.dart';

/// Opens the header's location sheet: every "choose / change location" button of the location states uses
/// it, so all of them change the one header location (#196).
void openHeaderLocationSheet(BuildContext context) => showHomeLocationBottomSheet(context);

/// No delivery location chosen yet (#196): the same state on Home, Markets, Stores, search and the market
/// pages, in place of any list (the app never shows another place's data). The button opens the header's
/// location sheet.
class ChooseLocationPage extends StatelessWidget {
  const ChooseLocationPage({super.key, this.onChoose});

  /// Defaults to [openHeaderLocationSheet].
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FillOrScroll(
      child: EmptyStatePageOnLocation(
        key: const ValueKey('choose-location-state'),
        title: l10n?.chooseYourLocation ?? 'Choose your location',
        description: l10n?.chooseYourLocationDescription ??
            'Pick your delivery location to see the markets, shops and products near you.',
        imageAsset: 'assets/images/icons/delivery_pin.png',
        actionLabel: l10n?.selectLocation ?? 'Select Location',
        onRetry: onChoose ?? () => openHeaderLocationSheet(context),
      ),
    );
  }
}

/// Location chosen but nothing serves it: [NoDeliveryLocationPage] ("We're not here yet", Change Location
/// opens the header's sheet), centred and scroll-safe.
class NotServedHerePage extends StatelessWidget {
  const NotServedHerePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FillOrScroll(
      child: NoDeliveryLocationPage(
        key: const ValueKey('not-served-state'),
        onRetry: () => openHeaderLocationSheet(context),
      ),
    );
  }
}

/// Fills the height it is given (so a centred child stays centred) and scrolls instead of overflowing when
/// that height is short (landscape phone, tablet with the keyboard up). With no height limit (inside a
/// list) it is just [child].
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (!constraints.hasBoundedHeight) return child;
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      );
    });
  }
}

/// Shows [builder] for the header's delivery location, or [ChooseLocationPage] while none is chosen (#196).
/// [onLocationChanged] runs when the location changes while this is on screen (not for the first build), so
/// the page can fetch again for the new place.
class HeaderLocationGate extends StatefulWidget {
  const HeaderLocationGate({
    super.key,
    required this.builder,
    this.onLocationChanged,
  });

  final Widget Function(BuildContext context, UserLocation location) builder;
  final ValueChanged<UserLocation?>? onLocationChanged;

  @override
  State<HeaderLocationGate> createState() => _HeaderLocationGateState();
}

class _HeaderLocationGateState extends State<HeaderLocationGate> {
  ValueListenable<Box<dynamic>>? _box;
  String? _key;

  @override
  void initState() {
    super.initState();
    _key = HeaderLocation.keyOf(HeaderLocation.current());
    try {
      _box = HeaderLocation.listenable()..addListener(_changed);
    } catch (_) {
      _box = null; // box not open (widget tests without Hive): nothing to listen to
    }
  }

  void _changed() {
    final location = HeaderLocation.current();
    final key = HeaderLocation.keyOf(location);
    if (key == _key || !mounted) return;
    _key = key;
    setState(() {});
    widget.onLocationChanged?.call(location);
  }

  @override
  void dispose() {
    _box?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = HeaderLocation.current();
    if (location == null) return const ChooseLocationPage();
    return widget.builder(context, location);
  }
}
