import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/delivery_zone_list/model/delivery_zone_detail_model.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../config/helper.dart';
import '../bloc/delivery_zone_detail/delivery_zone_detail_bloc.dart';
import '../widgets/map_section_delivery_zone.dart';

class DeliveryZoneDetailPage extends StatefulWidget {
  final int zoneId;
  const DeliveryZoneDetailPage({super.key, required this.zoneId});

  @override
  State<DeliveryZoneDetailPage> createState() => _DeliveryZoneDetailPageState();
}

class _DeliveryZoneDetailPageState extends State<DeliveryZoneDetailPage> {
  @override
  void initState() {
    super.initState();

    context
        .read<DeliveryZoneDetailBloc>()
        .add(FetchDeliveryZoneDetail(zoneId: widget.zoneId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DsPage(
      appBar: DsSubPageBar(
        title: l10n?.zoneDetails ?? 'Zone Details',
        onBack: () => Navigator.pop(context),
      ),
      body: BlocBuilder<DeliveryZoneDetailBloc, DeliveryZoneDetailState>(
        builder: (BuildContext context, DeliveryZoneDetailState state) {
          if (state is DeliveryZoneDetailLoaded) {
            final zone = state.deliveryZoneDetail;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Zone Header
                  _buildHeader(context: context, zone: zone),
                  const SizedBox(height: DsSpace.lg),

                  // Map Section
                  buildMapSection(context: context, zone: zone),
                  const SizedBox(height: DsSpace.lg),

                  // Zone Information
                  _buildZoneInformation(context: context, zone: zone),
                  const SizedBox(height: DsSpace.lg),

                  // Delivery Fees Section
                  _buildDeliveryFeesSection(context: context, zone: zone),
                  const SizedBox(height: DsSpace.lg),

                  // Delivery Times Section
                  _buildDeliveryTimesSection(context: context, zone: zone),
                  const SizedBox(height: DsSpace.lg),

                  // Coverage Details Section
                  _buildCoverageDetailsSection(context: context, zone: zone),
                ],
              ),
            );
          } else if (state is DeliveryZoneDetailLoading) {
            return const CustomCircularProgressIndicator();
          } else if (state is DeliveryZoneDetailFailed) {
            return Container();
          }
          return const CustomCircularProgressIndicator();
        },
      ),
    );
  }

  Widget _buildHeader(
      {required BuildContext context, required DeliveryZoneDetailData zone}) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final status = zone.status ?? 'Active';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            zone.name ?? '',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ds.textStrong,
                height: 1.2),
          ),
        ),
        const SizedBox(height: DsSpace.xs),
        Text(
          l10n?.viewDetailsAboutDeliveryZone ??
              'View details about delivery zone',
          style: DsText.subtitle(ds),
        ),
        const SizedBox(height: DsSpace.md),
        Wrap(
          spacing: DsSpace.sm,
          runSpacing: DsSpace.xs,
          children: [
            DsStatusPill(
              label: localizedActiveStatus(status),
              tone: status.toLowerCase() == 'active'
                  ? DsTone.success
                  : DsTone.neutral,
              icon: Icons.circle,
            ),
            if (zone.rushDeliveryEnabled ?? false)
              DsStatusPill(
                label: l10n?.rushDelivery ?? 'Rush Available',
                tone: DsTone.warning,
                icon: Icons.bolt_rounded,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildZoneInformation(
      {required BuildContext context, required DeliveryZoneDetailData zone}) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final active = zone.status?.toLowerCase() == 'active';

    return _SectionCard(
      icon: Icons.info_outline,
      title: l10n?.zoneInformation ?? 'Zone Information',
      children: [
        _buildInfoTile(
          context,
          icon: Icons.tag,
          label: l10n?.zoneId ?? 'Zone ID',
          value: zone.id?.toString() ?? 'N/A',
        ),
        _buildDivider(context),
        _buildInfoTile(
          context,
          icon: Icons.location_city,
          label: l10n?.zoneName ?? 'Zone Name',
          value: zone.name ?? 'N/A',
        ),
        _buildDivider(context),
        _buildInfoTile(
          context,
          icon: Icons.circle,
          label: l10n?.status ?? 'Status',
          value: zone.status != null
              ? localizedActiveStatus(zone.status!)
              : (l10n?.na ?? 'N/A'),
          valueColor: active ? ds.success : ds.text,
        ),
      ],
    );
  }

  Widget _buildDeliveryFeesSection(
      {required BuildContext context, required DeliveryZoneDetailData zone}) {
    final l10n = AppLocalizations.of(context);

    return _SectionCard(
      leading: Text(
        AppHelpers.currency,
        style: TextStyle(
            color: context.ds.brandText,
            fontSize: 20,
            fontWeight: FontWeight.w700),
      ),
      title: l10n?.deliveryFees ?? 'Delivery Fees',
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildFeeCard(
                  context,
                  icon: TablerIcons.truck_delivery,
                  label: l10n?.regularDelivery ?? 'Regular Delivery',
                  value:
                      '${AppHelpers.currency}${zone.regularDeliveryCharges ?? 0}',
                ),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: _buildFeeCard(
                  context,
                  icon: Icons.card_giftcard,
                  label: l10n?.freeDeliveryAbove ?? 'Free Delivery Above',
                  value:
                      '${AppHelpers.currency}${zone.freeDeliveryAmount ?? 0}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DsSpace.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildFeeCard(
                  context,
                  icon: Icons.route,
                  label: l10n?.perKMCharge ?? 'Per KM Charge',
                  value:
                      '${AppHelpers.currency}${zone.distanceBasedDeliveryCharges ?? 0}/km',
                ),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: _buildFeeCard(
                  context,
                  icon: Icons.store,
                  label: l10n?.perStoreFee ?? 'Per Store Fee',
                  value:
                      '${AppHelpers.currency}${zone.perStoreDropOffFee ?? 0}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DsSpace.md),
        _buildFeeCard(
          context,
          icon: Icons.add_outlined,
          label: l10n?.handlingFee ?? 'Handling Fee',
          value: '${AppHelpers.currency}${zone.handlingCharges ?? 0}',
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildDeliveryTimesSection(
      {required BuildContext context, required DeliveryZoneDetailData zone}) {
    final l10n = AppLocalizations.of(context);

    return _SectionCard(
      icon: Icons.access_time,
      title: l10n?.deliveryTimes ?? 'Delivery Times',
      children: [
        _buildTimeCard(
          context,
          icon: Icons.schedule,
          label: l10n?.regularTimePerKM ?? 'Regular Time Per KM',
          value: l10n?.cmnMinutesValue('${zone.deliveryTimePerKm ?? 0}') ??
              '${zone.deliveryTimePerKm ?? 0} min',
        ),
        const SizedBox(height: DsSpace.md),
        _buildTimeCard(
          context,
          icon: Icons.timer_outlined,
          label: l10n?.bufferTime ?? 'Buffer Time',
          value: l10n?.cmnMinutesValue('${zone.bufferTime ?? 0}') ??
              '${zone.bufferTime ?? 0} min',
        ),
      ],
    );
  }

  Widget _buildCoverageDetailsSection(
      {required BuildContext context, required DeliveryZoneDetailData zone}) {
    final l10n = AppLocalizations.of(context);
    final lat = zone.centerLatitude;
    final lng = zone.centerLongitude;

    return _SectionCard(
      icon: Icons.location_on,
      title: l10n?.coverageDetails ?? 'Coverage Details',
      children: [
        _buildInfoTile(
          context,
          icon: Icons.radio_button_unchecked,
          label: l10n?.radius ?? 'Radius',
          value: '${zone.radiusKm ?? 0} km',
        ),
        _buildDivider(context),
        _buildInfoTile(
          context,
          icon: Icons.location_pin,
          label: l10n?.centerCoordinates ?? 'Center Coordinates',
          value: lat == null ? 'N/A' : (lng == null ? lat : '$lat, $lng'),
          isCoordinate: true,
        ),
        if (zone.boundaryJson != null) ...[
          _buildDivider(context),
          _buildInfoTile(
            context,
            icon: Icons.polymer_outlined,
            label: l10n?.boundaryPoints ?? 'Boundary Points',
            value: '${zone.boundaryJson!.length} points',
          ),
        ],
      ],
    );
  }

  Widget _buildFeeCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isFullWidth = false,
  }) {
    final ds = context.ds;
    final iconTile = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
      child: Icon(icon, color: ds.onBrandSoft, size: 18),
    );

    return Container(
      padding: const EdgeInsets.all(DsSpace.md),
      decoration:
          BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
      child: isFullWidth
          ? Row(
              children: [
                iconTile,
                const SizedBox(width: DsSpace.md),
                Expanded(child: Text(label, style: DsText.body(ds))),
                Text(value, style: DsText.amount(ds)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                iconTile,
                const SizedBox(height: DsSpace.sm),
                Text(label, style: DsText.caption(ds)),
                const SizedBox(height: 2),
                Text(value, style: DsText.amount(ds)),
              ],
            ),
    );
  }

  Widget _buildTimeCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final ds = context.ds;

    return Container(
      padding: const EdgeInsets.all(DsSpace.md),
      decoration:
          BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
            child: Icon(icon, color: ds.onBrandSoft, size: 18),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(child: Text(label, style: DsText.body(ds))),
          Text(value, style: DsText.amount(ds)),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isCoordinate = false,
  }) {
    final ds = context.ds;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
      child: Row(
        children: [
          Icon(icon, color: ds.textMuted, size: 20),
          const SizedBox(width: DsSpace.md),
          Expanded(child: Text(label, style: DsText.body(ds))),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isCoordinate ? 12.5 : 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? ds.textStrong,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(color: context.ds.divider, height: 1);
  }
}

/// White card with an icon + bold title and the section's rows.
class _SectionCard extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final List<Widget> children;

  const _SectionCard(
      {this.icon, this.leading, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              leading ?? Icon(icon, color: ds.brandText, size: 20),
              const SizedBox(width: DsSpace.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title,
                      style: DsText.sectionTitle(ds).copyWith(fontSize: 16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: DsSpace.md),
          ...children,
        ],
      ),
    );
  }
}
