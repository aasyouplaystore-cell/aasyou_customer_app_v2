import 'package:flutter/material.dart';

import '../../../config/api_routes.dart';
import '../../../config/helper.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// One store review from GET seller-feedback?store_id= (client 27 Nov:
/// "(2 Reviews)" on the store page opened nothing).
class StoreReview {
  final int rating;
  final String title;
  final String description;
  final String userName;
  final DateTime? createdAt;

  const StoreReview({
    required this.rating,
    required this.title,
    required this.description,
    required this.userName,
    this.createdAt,
  });

  factory StoreReview.fromJson(Map<String, dynamic> j) {
    final user = j['user'];
    final rating = j['rating'];
    return StoreReview(
      rating: rating is num ? rating.round() : int.tryParse('$rating') ?? 0,
      title: '${j['title'] ?? ''}'.trim(),
      description: '${j['description'] ?? ''}'.trim(),
      userName: user is Map && (user['name'] ?? '').toString().trim().isNotEmpty
          ? user['name'].toString().trim()
          : AppLocales.current.shopCustomer,
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}'),
    );
  }

  /// Reviews out of the API body ({data: {data: [...]}}), skipping bad rows.
  static List<StoreReview> listFrom(dynamic body) {
    final page = body is Map ? body['data'] : null;
    final rows = page is Map ? page['data'] : null;
    if (rows is! List) return const [];
    return rows.whereType<Map>().map((m) => StoreReview.fromJson(Map<String, dynamic>.from(m))).toList();
  }
}

Future<void> showStoreReviewsSheet(
  BuildContext context, {
  required int storeId,
  required String storeName,
  required double rating,
  required int total,
}) {
  final ds = context.ds;
  if (dsSheetAsDialog(context)) {
    return showDsDialogSheet<void>(
      context,
      // The sheet's own title row has the close button; the frame's one made two X's (tablet audit).
      showClose: false,
      builder: (_) => _StoreReviewsSheet(storeId: storeId, storeName: storeName, rating: rating, total: total),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ds.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: DsRadius.sheetTop),
    builder: (_) => _StoreReviewsSheet(storeId: storeId, storeName: storeName, rating: rating, total: total),
  );
}

class _StoreReviewsSheet extends StatefulWidget {
  final int storeId;
  final String storeName;
  final double rating;
  final int total;

  const _StoreReviewsSheet({required this.storeId, required this.storeName, required this.rating, required this.total});

  @override
  State<_StoreReviewsSheet> createState() => _StoreReviewsSheetState();
}

class _StoreReviewsSheetState extends State<_StoreReviewsSheet> {
  late final Future<List<StoreReview>> _future = _load();

  Future<List<StoreReview>> _load() async {
    final response = await AppHelpers.apiBaseHelper
        .getAPICall(ApiRoutes.storeReviewsApi, {'store_id': widget.storeId, 'per_page': 50});
    return StoreReview.listFrom(response.data);
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return SizedBox(
      height: MediaQuery.of(context).size.height * (DsSheetScope.inDialogOf(context) ? 1 : 0.75),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // In the tablet dialog there is no drag handle above the title.
            padding: EdgeInsets.fromLTRB(
                DsSpace.xl, DsSheetScope.inDialogOf(context) ? DsSpace.lg : 0, DsSpace.sm, DsSpace.sm),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(
                    header: true,
                    child: Text(widget.storeName.toStoreDisplayName(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800, color: ds.textStrong, letterSpacing: 0.2)),
                  ),
                  const SizedBox(height: DsSpace.xs),
                  Row(children: [
                    DsRating(rating: widget.rating, pill: true),
                    const SizedBox(width: DsSpace.sm),
                    Text(
                        AppLocalizations.of(context)?.shopRatingDotReviews(widget.rating.toStringAsFixed(1), widget.total) ?? '${widget.rating.toStringAsFixed(1)}  •  ${widget.total} Reviews',
                        style: TextStyle(fontWeight: FontWeight.w600, color: ds.text)),
                  ]),
                ]),
              ),
              IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close, color: ds.textStrong),
                  onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Divider(height: 1, color: ds.divider),
          Expanded(
            child: FutureBuilder<List<StoreReview>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text(AppLocalizations.of(context)?.shopReviewsLoadFailed ?? 'Could not load reviews. Please try again later.', style: DsText.body(ds)));
                }
                final reviews = snap.data ?? const <StoreReview>[];
                if (reviews.isEmpty) {
                  return Center(child: Text(AppLocalizations.of(context)?.noReviewsAvailable ?? 'No reviews available', style: DsText.body(ds)));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(DsSpace.lg),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const SizedBox(height: DsSpace.md),
                  itemBuilder: (_, i) => _ReviewTile(reviews[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final StoreReview review;
  const _ReviewTile(this.review);

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final d = review.createdAt;
    return Container(
      padding: const EdgeInsets.all(DsSpace.md + 2),
      decoration: BoxDecoration(color: ds.bg, borderRadius: DsRadius.cardAll),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(review.userName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: ds.textStrong)),
          ),
          if (d != null) Text('${d.day}/${d.month}/${d.year}', style: DsText.caption(ds)),
        ]),
        const SizedBox(height: DsSpace.xs),
        Row(children: [
          for (var s = 1; s <= 5; s++)
            Icon(s <= review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 18, color: ds.isDark ? ds.warning : const Color(0xFFF59E0B)),
        ]),
        if (review.title.isNotEmpty) ...[
          const SizedBox(height: DsSpace.sm),
          Text(review.title, style: TextStyle(fontWeight: FontWeight.w700, color: ds.textStrong)),
        ],
        if (review.description.isNotEmpty) ...[
          const SizedBox(height: DsSpace.xs),
          Text(review.description, style: DsText.body(ds)),
        ],
      ]),
    );
  }
}
