import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/screens/home_page/bloc/brands/brands_bloc.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';

import '../../../l10n/app_localizations.dart';
import '../../../router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../utils/widgets/custom_circular_progress_indicator.dart';
import '../../product_listing_page/model/product_listing_type.dart';

class BrandsListPage extends StatefulWidget {
  final String categorySlug;
  const BrandsListPage({super.key, required this.categorySlug});

  @override
  State<BrandsListPage> createState() => _BrandsListPageState();
}

class _BrandsListPageState extends State<BrandsListPage> {

  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    context.read<BrandsBloc>().add(FetchBrands(categorySlug: widget.categorySlug));
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: AppLocalizations.of(context)!.brand,
      backgroundColor: context.ds.bg,
      showAppBar: true,
      showViewCart: true,
      body: BlocBuilder<BrandsBloc, BrandsState>(
        builder: (context, state){
          if(state is BrandsLoading) {
            return const CustomCircularProgressIndicator();
          }
          if(state is BrandsLoaded) {

            if (state.brandsData.isEmpty) {
              return const NoProductPage();
            }

            // Tablets: 5 (portrait) / 6 (landscape).
            final columns = context.isTablet
                ? DsLayout.columns(context, phone: 3, tablet: 5, wide: 6)
                : MediaQuery.of(context).size.width > 600
                    ? 6
                    : 3;
            return ListView(
              // Tablets: a centred column of at most DsSize.maxPageWidth.
                      padding: context.isTablet
                          ? DsLayout.pageInsets(context, top: DsSpace.lg, bottom: DsSpace.lg, maxWidth: DsSize.maxPageWidth)
                          : const EdgeInsets.all(DsSpace.lg),
              children: [
                DsCard(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = DsSpace.md;
                      final tileWidth = (constraints.maxWidth - (columns - 1) * spacing) / columns;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: DsSpace.lg,
                          // Square logo + gap + two label lines.
                          mainAxisExtent: tileWidth + 40,
                        ),
                        itemCount: state.brandsData.length,
                        itemBuilder: (context, index) {
                          final brand = state.brandsData[index];
                          final name = brand.title ?? (AppLocalizations.of(context)?.brand ?? 'Brand');
                          return DsCategoryTile(
                            label: name,
                            background: context.ds.isDark ? null : context.ds.bg,
                            // #224: the server's grey "LOGO" picture for a brand without a logo becomes
                            // the name's monogram (DsNetImage); real logos load as before.
                            image: DsNetImage(
                              path: brand.logo ?? '',
                              fallbackText: name,
                              fit: BoxFit.contain,
                              memCacheWidth: 200,
                            ),
                            onTap: () {
                              GoRouter.of(context).push(
                                  AppRoutes.productListing,
                                  extra: {
                                    'isTheirMoreCategory': false,
                                    'title': brand.title,
                                    'logo': brand.logo,
                                    'totalProduct': 10,
                                    'type': ProductListingType.brand,
                                    'identifier': brand.slug,
                                  }
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: DsCartBar.reservedHeight),
              ],
            );

          }
          if( state is BrandsFailed) {
            return const NoProductPage();
          }
          return const Center(child: CustomCircularProgressIndicator());
        }
      )
    );
  }
}
