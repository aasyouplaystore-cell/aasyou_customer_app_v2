import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/bloc/settings_bloc/settings_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/screens/notification_page/bloc/notification_bloc.dart';
import 'package:aasyou/screens/notification_page/view/widgets/notification_card.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';

import '../../../l10n/app_localizations.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(FetchNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(
        title: l10n?.notifications ?? 'Notifications',
        actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'mark_all_read') {
              context.read<NotificationBloc>().add(MarkAllAsRead());
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'mark_all_read',
              child: Row(
                children: [
                  const Icon(Icons.done_all, size: 20),
                  const SizedBox(width: 8),
                  Text(l10n?.markAllAsRead ?? 'Mark all as read'),
                ],
              ),
            ),
          ],
          tooltip: context.l10n.dsMoreOptions,
          icon: const Icon(Icons.more_vert),
        ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          // ── Loading (initial) ────────────────────────────────────────────
          if (state is NotificationLoading) {
            return const Center(child: DsLoader());
          }

          // ── Loaded ───────────────────────────────────────────────────────
          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) {
              return _EmptyNotificationState(
                onRetry: () =>
                    context.read<NotificationBloc>().add(FetchNotifications()),
              );
            }

            return CustomRefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(FetchNotifications());
                context.read<SettingsBloc>().add(FetchSettingsData(context: context));
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo is ScrollUpdateNotification &&
                      !state.hasReachedMax &&
                      !state.isLoadingMore &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 100) {
                    context
                        .read<NotificationBloc>()
                        .add(FetchMoreNotifications());

                  }
                  return false;
                },
                child: ListView.builder(
                  padding: DsLayout.pageInsets(context,
                      top: DsSpace.md, bottom: DsSpace.xxl),
                  itemCount: state.hasReachedMax
                      ? state.notifications.length
                      : state.notifications.length + 1,
                  itemBuilder: (context, index) {
                    // ── Load-more spinner at the bottom ──────────────────
                    if (index >= state.notifications.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: DsSpace.lg),
                        child: Center(child: DsLoader(size: 28)),
                      );
                    }

                    return NotificationCard(
                      notification: state.notifications[index],
                    );
                  },
                ),
              ),
            );
          }

          // ── Failed ───────────────────────────────────────────────────────
          if (state is NotificationFailed) {
            return _EmptyNotificationState(
              message: state.error,
              onRetry: () =>
                  context.read<NotificationBloc>().add(FetchNotifications()),
            );
          }

          // ── Fallback ─────────────────────────────────────────────────────
          return _EmptyNotificationState(
            onRetry: () =>
                context.read<NotificationBloc>().add(FetchNotifications()),
          );
        },
      ),
    );
  }
}

/// ── Empty / Error State Widget ────────────────────────────────────────────
class _EmptyNotificationState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _EmptyNotificationState({
    this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DsEmptyState(
      icon: Icons.notifications_off_outlined,
      title: l10n?.cmnNoNotifications ?? 'No Notifications',
      message: message ??
          l10n?.cmnAllCaughtUp ??
          "You're all caught up! Check back later for updates.",
      actionLabel: l10n?.retry ?? 'Retry',
      onAction: onRetry,
    );
  }
}
