import 'package:flutter/material.dart';

import '../../../config/api_routes.dart';
import '../../../config/helper.dart';
import '../../../config/theme.dart';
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
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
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
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 8, 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.storeName.toStoreDisplayName(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(AppTheme.ratingStarIconFilled, size: 16, color: AppTheme.ratingStarColor),
                    const SizedBox(width: 4),
                    Text(AppLocalizations.of(context)?.shopRatingDotReviews(widget.rating.toStringAsFixed(1), widget.total) ?? '${widget.rating.toStringAsFixed(1)}  •  ${widget.total} Reviews',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ]),
              ),
              IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<StoreReview>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text(AppLocalizations.of(context)?.shopReviewsLoadFailed ?? 'Could not load reviews. Please try again later.'));
                }
                final reviews = snap.data ?? const <StoreReview>[];
                if (reviews.isEmpty) {
                  return Center(child: Text(AppLocalizations.of(context)?.noReviewsAvailable ?? 'No reviews available'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const Divider(height: 24),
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
    final d = review.createdAt;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        for (var s = 1; s <= 5; s++)
          Icon(s <= review.rating ? AppTheme.ratingStarIconFilled : Icons.star_border,
              size: 16, color: AppTheme.ratingStarColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(review.userName,
              overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        if (d != null)
          Text('${d.day}/${d.month}/${d.year}', style: const TextStyle(fontSize: 12, color: Color(0xFF7A7A7A))),
      ]),
      if (review.title.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(review.title, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
      if (review.description.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(review.description),
      ],
    ]);
  }
}
