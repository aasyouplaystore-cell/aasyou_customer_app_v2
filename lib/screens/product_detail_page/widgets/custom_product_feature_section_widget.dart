import 'package:flutter/material.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// The seller's highlight sections ("Why you will love it"): a white card per section, a round picture, a
/// bold line and a short description for every feature.
class CustomProductFeatureSectionWidget extends StatelessWidget {
  final List<CustomProductFeaturedSections> sections;

  const CustomProductFeatureSectionWidget({
    super.key,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const SizedBox.shrink();
    }
    final ds = context.ds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections.map((section) {
        final fields = section.fields ?? [];

        if (fields.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: DsSpace.sm),
          child: DsCard(
            padding: const EdgeInsets.all(DsSpace.lg),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section title (e.g. "Say Yes to fresh!", "Why Choose Us", etc.)
                  if (section.title?.isNotEmpty == true)
                    Semantics(
                      header: true,
                      child: Text(section.title!, style: DsText.sectionTitle(ds)),
                    ),

                  // Optional section description/subtitle
                  if (section.description?.isNotEmpty == true) ...[
                    const SizedBox(height: DsSpace.xs),
                    Text(section.description!, style: DsText.subtitle(ds)),
                  ],

                  SizedBox(
                      height: section.title != null || section.description != null
                          ? DsSpace.lg
                          : 0),

                  // All feature items (fields) of this section
                  for (var i = 0; i < fields.length; i++) ...[
                    if (i > 0) const SizedBox(height: DsSpace.lg),
                    _buildFeatureItem(
                      context,
                      image: fields[i].image ?? '',
                      title: fields[i].title ??
                          (AppLocalizations.of(context)?.shopFeature ?? 'Feature'),
                      description: fields[i].description ?? '',
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required String image,
    required String title,
    required String description,
  }) {
    final ds = context.ds;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipOval(
          child: Container(
            width: 56,
            height: 56,
            color: ds.brandSoft,
            alignment: Alignment.center,
            child: CustomImageContainer(
              imagePath: image,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: DsSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: DsText.cardTitle(ds)),
              if (description.trim().isNotEmpty) ...[
                const SizedBox(height: DsSpace.xs),
                Text(description, style: DsText.body(ds)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
