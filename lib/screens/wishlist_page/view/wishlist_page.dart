import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/get_user_wishlist_bloc/get_user_wishlist_bloc.dart';
import '../bloc/get_user_wishlist_bloc/get_user_wishlist_state.dart';
import '../widgets/create_wishlist_dialog.dart';
import '../widgets/empty_wishlist_state.dart';
import '../widgets/wishlist_item_card.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {

  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    context.read<UserWishlistBloc>().add(GetUserWishlistRequest());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      backgroundColor: context.ds.bg,
      appBar: AppBar(
        title: Text(l10n?.myWishlist ?? 'My Wishlist'),
        actions: [
          IconButton(
            onPressed: () {
              _showCreateWishlistDialog(context);
            },
            icon: const Icon(Icons.add),
            tooltip: l10n?.createNewWishlist ?? 'Create new wishlist',
          ),
          const SizedBox(width: DsSpace.xs),
        ],
      ),
      body: BlocBuilder<UserWishlistBloc, UserWishlistState>(
        builder: (context, state) {
          if (state is UserWishlistLoading) {
            return const CustomCircularProgressIndicator();
          } else if (state is UserWishlistLoaded) {
            return _buildLoadedState(context, state);
          } else if (state is UserWishlistFailed) {
            return _buildErrorState(context, state.message);
          }
          return _buildEmptyState(context);
        },
      ),
    );
  }

  Widget _buildLoadedState(BuildContext context, UserWishlistLoaded state) {
    if (state.wishlistData.isEmpty) {
      return _buildEmptyState(context);
    }
    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<UserWishlistBloc>();
        bloc.add(GetUserWishlistRequest());
        await bloc.stream.first;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo){
          if (scrollInfo is ScrollUpdateNotification &&
              !state.hasReachedMax &&
              scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 200) {

            context.read<UserWishlistBloc>().add(
              GetMoreUserWishlistRequest(),
            );
          }
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(DsSpace.lg),
          itemCount: state.hasReachedMax ? state.wishlistData.length : state.wishlistData.length + 1,
          itemBuilder: (context, index) {
            if (index >= state.wishlistData.length) {
              return const CustomCircularProgressIndicator();
            }
            final wishlistItem = state.wishlistData[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: DsSpace.md),
              child: WishlistItemCard(
                wishlistItem: wishlistItem,
                onEdit: (value) {
                  context.read<UserWishlistBloc>().add(UpdateUserWishlist(
                    title: value,
                    wishlistId: wishlistItem.id!
                  ));
                },
                onDelete: () {
                  context.read<UserWishlistBloc>().add(DeleteWishlist(
                    wishlistId: wishlistItem.id!
                  ));
                },
                onTap: () {
                  GoRouter.of(context).push(
                    AppRoutes.wishlistProduct,
                    extra: {
                      'wishlist-id': wishlistItem.id
                    }
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<UserWishlistBloc>();
        bloc.add(GetUserWishlistRequest());
        await bloc.stream.first;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height -
              AppBar().preferredSize.height -
              MediaQuery.of(context).padding.top,
          child: const EmptyWishlistWidget(),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<UserWishlistBloc>();
        bloc.add(GetUserWishlistRequest());
        await bloc.stream.first;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height -
              AppBar().preferredSize.height -
              MediaQuery.of(context).padding.top,
          child: DsEmptyState(
            icon: Icons.error_outline_rounded,
            title: l10n?.somethingWentWrong ?? 'Something went wrong',
            message: message,
            actionLabel: l10n?.tryAgain ?? 'Try Again',
            onAction: () {
              context.read<UserWishlistBloc>().add(GetUserWishlistRequest());
            },
          ),
        ),
      ),
    );
  }

  void _showCreateWishlistDialog(BuildContext context) async {
    final result = await CreateWishlistDialog.show(context);

    if (result != null && result.isNotEmpty) {
      if (context.mounted) {
        context.read<UserWishlistBloc>().add(CreateNewWishlist(title: result));
      }
    }
  }
}