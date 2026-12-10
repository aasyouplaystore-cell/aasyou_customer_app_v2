import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/shopping_list_page/bloc/shopping_list_bloc/shopping_list_bloc.dart';
import 'package:aasyou/screens/shopping_list_page/widgets/shopping_list_widget.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class ShoppingListResultPage extends StatefulWidget {
  const ShoppingListResultPage({super.key});

  @override
  State<ShoppingListResultPage> createState() => _ShoppingListResultPageState();
}

class _ShoppingListResultPageState extends State<ShoppingListResultPage> {
  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      showViewCart: true,
      backgroundColor: context.ds.bg,
      title: AppLocalizations.of(context)!.shoppingList,
      showAppBar: true,
      body: BlocBuilder<ShoppingListBloc, ShoppingListState>(
        builder: (BuildContext context, ShoppingListState state) {

          if(state is ShoppingListLoaded) {
            final shoppingListLength = state.shoppingListData.where((item) => item.totalProducts! > 0 ).length;
            // Tablets: the keyword rails sit in a centred DsSize.maxPageWidth column.
            return shoppingListLength > 0 ? DsContent(
              maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth),
              child: ListView.separated(
                padding: const EdgeInsets.only(top: DsSpace.sm, bottom: DsCartBar.reservedHeight),
                itemCount: shoppingListLength,
                separatorBuilder: (_, __) => const SizedBox(height: DsSpace.sm),
                itemBuilder: (context, index) {
                  return ShoppingListWidget(
                      product: state.shoppingListData[index].products,
                      title: state.shoppingListData[index].keyword ?? '',
                      totalProducts: state.shoppingListData[index].totalProducts ?? 0,
                  );
                }
            )) : const NoProductPage();
          }
          if(state is ShoppingListLoading){
            return const CustomCircularProgressIndicator();
          }
          return const CustomCircularProgressIndicator();
        },
      )
    );
  }
}
