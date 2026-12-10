// lib/shared/widgets/main_scaffold.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/needs/data/need_draft_exit_guard.dart';
import '../../../features/notifications/presentation/cubit/notification_cubit.dart';
import '../../../l10n/app_localizations.dart';
import 'offline_connection_listener.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({
    super.key,
    required this.child,
    required this.shellNavigatorKey,
  });

  final Widget child;
  final GlobalKey<NavigatorState> shellNavigatorKey;

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(AppRoutes.home) ||
        location.startsWith(AppRoutes.dashboard)) {
      return 0;
    }
    if (location.startsWith(AppRoutes.watchlist)) {
      return 1;
    }
    if (location.startsWith(AppRoutes.listingCreate) ||
        location.startsWith(AppRoutes.forexCreate) ||
        location.startsWith(AppRoutes.needsCreate)) {
      return 2;
    }
    if (location.startsWith(AppRoutes.positions) ||
        location.startsWith(AppRoutes.activity) ||
        location.startsWith(AppRoutes.myListings)) {
      return 3;
    }
    if (location.startsWith(AppRoutes.account)) {
      return 4;
    }
    return 0;
  }

  Future<void> _navigate(BuildContext context, String route) async {
    if (!await NeedDraftExitGuard.confirmExit(context) || !context.mounted) {
      return;
    }
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<NotificationCubit>()..load(),
      child: BlocListener<NotificationCubit, NotificationState>(
        listenWhen: (previous, current) {
          if (previous is! NotificationLoaded ||
              current is! NotificationLoaded) {
            return false;
          }
          if (current.notifications.isEmpty) return false;
          final latest = current.notifications.first;
          final prevIds = previous.notifications.map((n) => n.id).toSet();
          return !latest.isRead && !prevIds.contains(latest.id);
        },
        listener: (context, state) {
          if (state is! NotificationLoaded || state.notifications.isEmpty) {
            return;
          }
          final latest = state.notifications.first;
          final messenger = ScaffoldMessenger.maybeOf(context);
          if (messenger == null) return;
          final l10n = AppLocalizations.of(context)!;
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    latest.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (latest.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      latest.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              action: SnackBarAction(
                label: l10n.tapToView,
                onPressed: () {
                  context.read<NotificationCubit>().markAsRead(latest.id);
                  final route = latest.deepLinkRoute ?? AppRoutes.notifications;
                  context.push(route);
                },
              ),
            ),
          );
        },
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: child),
              const OfflineConnectionListener(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.15),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    // 1. Home
                    _buildNavTab(
                      context,
                      icon: Icons.home_rounded,
                      label: AppLocalizations.of(context)!.navHome,
                      isSelected: currentIndex == 0,
                      onTap: () {
                        _navigate(context, AppRoutes.home);
                      },
                    ),
                    // 2. Watchlist
                    _buildNavTab(
                      context,
                      icon: Icons.star_outline_rounded,
                      selectedIcon: Icons.star_rounded,
                      label: AppLocalizations.of(context)!.navWatchlist,
                      isSelected: currentIndex == 1,
                      onTap: () {
                        _navigate(context, AppRoutes.watchlist);
                      },
                    ),
                    // 3. Center + Button (TikTok-style prominent button, NO text)
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: AppLocalizations.of(context)!.homeCreateNeed,
                        child: GestureDetector(
                          onTap: () {
                            _navigate(context, AppRoutes.needsCreate);
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: Container(
                              width: 46,
                              height: 32,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                color: theme.colorScheme.onPrimary,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // 4. Activity
                    _buildNavTab(
                      context,
                      icon: Icons.receipt_long_outlined,
                      label: AppLocalizations.of(context)!.navActivity,
                      isSelected: currentIndex == 3,
                      onTap: () {
                        _navigate(context, AppRoutes.positions);
                      },
                    ),
                    // 5. Account (with incomplete steps red dot)
                    _buildNavTabAccount(
                      context,
                      isSelected: currentIndex == 4,
                      onTap: () {
                        _navigate(context, AppRoutes.account);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab(
    BuildContext context, {
    required IconData icon,
    IconData? selectedIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final baseColor = Theme.of(context).colorScheme.onSurface;
    final color = isSelected ? baseColor : baseColor.withValues(alpha: 0.5);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? selectedIcon ?? icon : icon,
                size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTabAccount(
    BuildContext context, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final baseColor = Theme.of(context).colorScheme.onSurface;
    final color = isSelected ? baseColor : baseColor.withValues(alpha: 0.5);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                final user =
                    authState is AuthAuthenticated ? authState.user : null;
                final hasIncomplete = user?.hasIncompleteAccountSteps ?? false;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.person_rounded
                          : Icons.person_outline_rounded,
                      size: 22,
                      color: color,
                    ),
                    if (hasIncomplete)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 2),
            Text(
              AppLocalizations.of(context)!.navAccount,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
