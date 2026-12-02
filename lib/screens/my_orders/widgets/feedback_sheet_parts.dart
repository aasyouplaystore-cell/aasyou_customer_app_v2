import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Colour of an unrated star: 3:1 on the card in both themes (graphic contrast), unlike the page's hairline grey.
Color unratedStarColor(DsPalette ds) => ds.isDark ? const Color(0xFF6B7280) : const Color(0xFF8B93A1);

/// Shared body of the seller and delivery-partner feedback sheets: header, star rating, title and
/// description fields, submit and (when editing) delete buttons, in the ds sheet frame. The sheets keep
/// their own bloc and validation logic and only hand their state over.
class FeedbackSheetBody extends StatelessWidget {
  const FeedbackSheetBody({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.onRatingChanged,
    required this.titleController,
    required this.descController,
    required this.titleHint,
    required this.isEdit,
    required this.isLoading,
    required this.onSubmit,
    this.onDelete,
    this.descAction = TextInputAction.done,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double rating;
  final ValueChanged<double> onRatingChanged;
  final TextEditingController titleController;
  final TextEditingController descController;
  final String titleHint;
  final bool isEdit;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback? onDelete;
  final TextInputAction descAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DsSheet(
        showClose: true,
        padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
        footer: Column(
          children: [
            DsButton(
              label: isLoading
                  ? (isEdit ? l10n.updating : l10n.submitting)
                  : (isEdit ? l10n.updateFeedback : l10n.submitFeedback),
              loading: isLoading,
              onPressed: onSubmit,
            ),
            if (onDelete != null) ...[
              const SizedBox(height: DsSpace.sm),
              DsButton(
                label: l10n.deleteFeedback,
                variant: DsButtonVariant.outline,
                destructive: true,
                onPressed: isLoading ? null : onDelete,
              ),
            ],
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                    child: Icon(icon, size: 26, color: ds.brandText),
                  ),
                  const SizedBox(width: DsSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(header: true, child: Text(title, style: DsText.sectionTitle(ds))),
                        const SizedBox(height: 2),
                        Text(subtitle, style: DsText.subtitle(ds)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DsSpace.xl),
              Center(
                child: Column(
                  children: [
                    RatingBar.builder(
                      initialRating: rating,
                      minRating: 1,
                      itemCount: 5,
                      itemSize: 40,
                      itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                      glow: false,
                      itemBuilder: (_, __) => const Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
                      unratedColor: unratedStarColor(ds),
                      onRatingUpdate: (r) {
                        HapticFeedback.lightImpact();
                        onRatingChanged(r);
                      },
                    ),
                    const SizedBox(height: DsSpace.sm),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        rating > 0
                            ? (rating > 1 ? l10n.stars(rating.toInt()) : l10n.star(rating.toInt()))
                            : l10n.tapToRate,
                        key: ValueKey(rating),
                        style: DsText.subtitle(ds),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DsSpace.xl),
              DsTextField(
                controller: titleController,
                hint: titleHint,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: DsSpace.lg),
              DsTextField(
                controller: descController,
                hint: l10n.shareMoreDetails,
                maxLines: 4,
                textInputAction: descAction,
              ),
              const SizedBox(height: DsSpace.sm),
            ],
          ),
        ),
      ),
    );
  }
}
