// lib/features/account/presentation/pages/account_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/app_lock_service.dart';
import '../../../../core/services/language_service.dart';
import '../../../../core/services/theme_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/language_selector_sheet.dart';
import '../../../provider/domain/entities/provider_capability.dart';
import '../../../provider/domain/entities/provider_category_type.dart';
import '../../../provider/presentation/cubit/capabilities_cubit.dart';
import '../../../provider/presentation/cubit/capabilities_state.dart';
import '../../../referrals/domain/models/referral_dashboard.dart';
import '../../../referrals/presentation/cubit/referral_cubit.dart';
import '../../domain/models/user_profile.dart';
import '../cubit/profile_cubit.dart';

ProviderCategoryType? _accountProviderIdentity(
  ProviderCapability capability,
  Map<String, ProviderCategoryType> categoryTypes,
) {
  if (capability.isWork) return ProviderCategoryType.individual;
  return ProviderCategoryType.fromValue(capability.identityType) ??
      categoryTypes[capability.categorySlug];
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..load(),
      child: const _AccountView(),
    );
  }
}

class _AccountView extends StatelessWidget {
  const _AccountView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            BlocListener<ProfileCubit, ProfileCubitState>(
              listener: (context, state) {
                if (state is ProfileCubitLoaded && state.justSaved) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text(AppLocalizations.of(context)!.profileUpdated)));
                }
                if (state is ProfileCubitError &&
                    !isNetworkErrorMessage(state.message)) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.danger));
                }
              },
            ),
            BlocListener<AuthBloc, AuthState>(
              listener: (context, authState) {
                if (authState is AuthAuthenticated) {
                  context.read<ProfileCubit>().refresh();
                }
              },
            ),
          ],
          child: BlocBuilder<ProfileCubit, ProfileCubitState>(
            builder: (context, state) {
              if (state is ProfileCubitLoading ||
                  state is ProfileCubitInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProfileCubitError) {
                return ErrorState(
                  message: state.message,
                  onRetry: () => context.read<ProfileCubit>().refresh(),
                );
              }

              final profile =
                  state is ProfileCubitLoaded ? state.profile : null;
              final authState = context.read<AuthBloc>().state;

              return RefreshIndicator(
                onRefresh: () => context.read<ProfileCubit>().refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header ────────────────────────────────────────────
                      Row(children: [
                        Text(AppLocalizations.of(context)!.accountTitle,
                            style: Theme.of(context).textTheme.headlineMedium),
                        const Spacer(),
                        IconButton(
                          tooltip: AppLocalizations.of(context)!.settingsTitle,
                          onPressed: () => _showSettingsSheet(context),
                          icon: const Icon(Icons.settings_outlined, size: 22),
                        ),
                      ]),
                      const SizedBox(height: 8),

                      // ── Profile card ──────────────────────────────────────
                      _ProfileHeaderCard(
                        profile: profile,
                        onTap: () => context.push(AppRoutes.profile),
                      ),
                      const SizedBox(height: 12),

                      // ── Stats row ─────────────────────────────────────────
                      // Fix: `CrossAxisAlignment.stretch` was here to make the
                      // three chips equal height, but this Row lives inside a
                      // Column inside a SingleChildScrollView — an unbounded
                      // height context. `stretch` demands children fill the
                      // Row's own height, which becomes "stretch to infinity"
                      // in an unbounded parent and crashes layout. Removed:
                      // Row already sizes to its tallest child by default,
                      // which is sufficient since all three _StatChips share
                      // identical internal structure.
                      Row(
                        children: [
                          _StatChip(
                            label: AppLocalizations.of(context)!.statListings,
                            subtitle: AppLocalizations.of(context)!
                                .statListingsSubtitle,
                            value: '${profile?.activeListings ?? 0}',
                            color: AppColors.accent,
                            icon: Icons.article_outlined,
                          ),
                          const SizedBox(width: 8),
                          _StatChip(
                            label: AppLocalizations.of(context)!.statOffers,
                            subtitle: AppLocalizations.of(context)!
                                .statOffersSubtitle,
                            value: '${profile?.activeOffers ?? 0}',
                            color: AppColors.success,
                            icon: Icons.handshake_outlined,
                          ),
                          const SizedBox(width: 8),
                          _StatChip(
                            label: AppLocalizations.of(context)!.statMatches,
                            subtitle: AppLocalizations.of(context)!
                                .statMatchesSubtitle,
                            value: '${profile?.revealedContacts ?? 0}',
                            color: AppColors.purple,
                            icon: Icons.track_changes_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // ── Trust & Reputation ────────────────────────────────
                      SectionHeader(
                          AppLocalizations.of(context)!.trustReputation),
                      if (profile != null) _TrustPanel(profile: profile),

                      const SectionHeader('Plans & interests'),
                      Card(
                        child: _ActionRow(
                          icon: Icons.event_note_outlined,
                          label: 'Manage interests & plans',
                          onTap: () => context.push(AppRoutes.accountPlans),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ── Your Services ────────────────────────────────────
                      SectionHeader(AppLocalizations.of(context)!.yourServices),
                      const _YourServicesSection(),
                      const SizedBox(height: 8),

                      // ── Subscription ──────────────────────────────────────
                      SectionHeader(
                          AppLocalizations.of(context)?.subscription ??
                              'Subscription'),
                      _SubscriptionCard(profile: profile),
                      const SizedBox(height: 8),
                      if (authState is AuthAuthenticated &&
                          authState.user.subscriptionPlan !=
                              SubscriptionPlan.pro)
                        _UpgradeButton(
                          onTap: () => context.push(AppRoutes.pricing),
                          label: authState.user.subscriptionPlan ==
                                  SubscriptionPlan.lender
                              ? (AppLocalizations.of(context)?.upgradeToPro ??
                                  'Upgrade to Pro')
                              : (AppLocalizations.of(context)
                                      ?.viewPlansUpgrade ??
                                  'View plans'),
                        ),

                      SectionHeader(
                          AppLocalizations.of(context)?.referAndEarn ??
                              'Refer & Earn'),
                      BlocProvider(
                        create: (_) => getIt<ReferralCubit>()..load(),
                        child: _AccountReferralCard(
                          onOpen: () => context.push(AppRoutes.referrals),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        AppLocalizations.of(context)?.nipanzeDisclaimer ??
                            'Nipanze connects Requesters with Providers. Agreements are private between users.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              height: 1.5,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final userPhone =
        authState is AuthAuthenticated ? authState.user.phone : null;
    final userCountryCode =
        authState is AuthAuthenticated ? authState.user.country : null;
    final userCountry = (userCountryCode != null && userCountryCode.isNotEmpty)
        ? EastAfricaCountries.findByCode(userCountryCode)
        : (userPhone != null && userPhone.isNotEmpty
            ? EastAfricaCountries.findByPhone(userPhone)
            : EastAfricaCountries.uganda);

    showModalBottomSheet<void>(
        context: context,
        // Account is shown inside the tab shell. Present the settings sheet
        // above that shell so it also covers the persistent bottom navigation.
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetCtx) {
          final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
          final sheetBg = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
          final sheetText = isDark ? AppColors.textDark : AppColors.textLight;
          final sheetDivider =
              isDark ? AppColors.borderDark : AppColors.borderLight;

          return Container(
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 32,
                      height: 4,
                      margin: const EdgeInsets.only(top: 8, bottom: 4),
                      decoration: BoxDecoration(
                        color: sheetText.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Text(
                      AppLocalizations.of(sheetCtx)!.settingsTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: sheetText,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: sheetDivider),
                  _ThemeToggleRow(),
                  Divider(height: 1, color: sheetDivider),
                  // Language row – switch app language dynamically
                  ValueListenableBuilder<Locale?>(
                    valueListenable: LanguageService.instance.notifier,
                    builder: (ctx, _, __) {
                      final lang = LanguageService.instance.currentLanguage;
                      return _ActionRow(
                        icon: Icons.language_rounded,
                        label: AppLocalizations.of(sheetCtx)!.selectLanguage,
                        trailing:
                            _SettingsBadge('${lang.flag} ${lang.nativeName}'),
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          showLanguageSelectorSheet(context);
                        },
                      );
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  // Subscription Currency row – locked to registered phone country code
                  _ActionRow(
                    icon: Icons.monetization_on_outlined,
                    label:
                        AppLocalizations.of(sheetCtx)?.subscriptionCurrency ??
                            'Subscription Currency',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SettingsBadge(
                            '${userCountry.flag} ${userCountry.currency}'),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14,
                          color: isDark
                              ? AppColors.text3Dark
                              : AppColors.text3Light,
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showCurrencyLockedInfoDialog(context, userCountry);
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  _ActionRow(
                    icon: Icons.lock_outline_rounded,
                    label:
                        AppLocalizations.of(sheetCtx)?.security ?? 'Security',
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showSecuritySheet(context);
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  _ActionRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: AppLocalizations.of(sheetCtx)!.contactUs,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showContactDialog(context);
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  _ActionRow(
                    icon: Icons.groups_outlined,
                    label: AppLocalizations.of(sheetCtx)!.community,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showCommunityDialog(context);
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  _ActionRow(
                    icon: Icons.gavel_outlined,
                    label: AppLocalizations.of(sheetCtx)!.legal,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _showLegalDialog(context);
                    },
                  ),
                  Divider(height: 1, color: sheetDivider),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        _showSignOutConfirmation(context);
                      },
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger)),
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: Text(AppLocalizations.of(sheetCtx)!.signOut),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }

  void _showCurrencyLockedInfoDialog(
      BuildContext context, CountryInfo country) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.lock_outline_rounded,
                color: AppColors.accent, size: 20),
            const SizedBox(width: 8),
            Text(
              l10n?.subscriptionCurrency ?? 'Subscription Currency',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.subscriptionCurrencyDesc(
                      country.currency, country.name, country.dialCode) ??
                  'Your subscription currency is set to ${country.currency} (${country.name}) based on your registered phone number region (${country.dialCode}).',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
            Text(
              l10n?.subscriptionCurrencyLocked ??
                  'Subscription currency is locked to your phone number region for payment compatibility and cannot be changed manually.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.understood ?? 'Understood'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contact Us'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Have questions or need support? Reach out to us via email:'),
            SizedBox(height: 12),
            Text(
              'support@nipanze.com',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.accent),
            ),
            SizedBox(height: 8),
            Text('We typically respond within 24 hours.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCommunityDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Community'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Join the conversation, ask questions, and share feedback with other users:'),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    color: AppColors.accent),
                SizedBox(width: 8),
                Text('Telegram Community',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.forum_outlined, color: AppColors.purple),
                SizedBox(width: 8),
                Text('Discord Server',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLegalDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Legal'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms of Service',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                'By using Nipanze, you agree that Nipanze is a non-custodial matchmaking platform. We do not hold, move, or settle funds. All transactions occur directly between participants at their own risk.',
                style: TextStyle(fontSize: 12),
              ),
              SizedBox(height: 12),
              Text(
                'Privacy Policy',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                'We respect your privacy and data ownership. We encrypt all private user identifiers and will never sell your personal data without your consent.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSecuritySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final sheetBg = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
        final sheetText = isDark ? AppColors.textDark : AppColors.textLight;
        final sheetDivider =
            isDark ? AppColors.borderDark : AppColors.borderLight;

        return Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: ValueListenableBuilder<bool>(
              valueListenable: AppLockService.instance.enabled,
              builder: (context, enabled, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 8),
                      child: Text(
                        'Security',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: sheetText,
                        ),
                      ),
                    ),
                    Divider(height: 1, color: sheetDivider),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.fingerprint_rounded),
                      title:
                          Text('App Lock', style: TextStyle(color: sheetText)),
                      subtitle: Text(
                        'Require biometrics or device PIN after cold start or 30 seconds in the background.',
                        style: TextStyle(
                            color: isDark
                                ? AppColors.text2Dark
                                : AppColors.text2Light),
                      ),
                      value: enabled,
                      onChanged: (value) async {
                        final ok =
                            await AppLockService.instance.setEnabled(value);
                        if (!context.mounted) return;
                        if (!ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'App Lock is not available on this device.',
                              ),
                              backgroundColor: AppColors.danger,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showSignOutConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.signOut),
        content: Text(AppLocalizations.of(context)!.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              context.read<AuthBloc>().add(const AuthSignOutRequested());
              context.go(AppRoutes.login);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(AppLocalizations.of(context)!.signOut),
          ),
        ],
      ),
    );
  }
}

// ── Profile Header Card ────────────────────────────────────────────────────────

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile, required this.onTap});
  final UserProfile? profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor =
        isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tertiaryTextColor =
        isDark ? AppColors.text3Dark : AppColors.text3Light;
    final isVerified = profile?.isKycApproved == true;
    return Material(
      color: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? AppColors.borderDark.withValues(alpha: 0.5)
                  : AppColors.borderLight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              // Fix: wrapped in a Stack with a small checkmark badge
              // overlaid on the bottom-right corner, matching the "Verified"
              UserAvatar(
                avatarUrl: profile?.avatarUrl,
                initials: profile?.initials ?? 'U',
                radius: 29,
                isVerified: isVerified,
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + verified pill
                    Row(children: [
                      Flexible(
                        child: Text(
                          profile?.fullName?.trim().isNotEmpty == true
                              ? profile!.fullName!.trim()
                              : 'User',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isVerified) ...[
                        const SizedBox(width: 7),
                        _VerifiedBadge(),
                      ],
                    ]),
                    const SizedBox(height: 6),
                    // Location
                    Row(children: [
                      Icon(Icons.location_on_outlined,
                          size: 12, color: tertiaryTextColor),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          profile?.district ??
                              AppLocalizations.of(context)!.districtNotSet,
                          style: TextStyle(
                              fontSize: 11, color: secondaryTextColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    // Member since
                    if (profile?.memberSince != null) ...[
                      const SizedBox(height: 3),
                      Row(children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 11, color: tertiaryTextColor),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context)!.memberSince(
                              DateFormat('MMM yyyy')
                                  .format(profile!.memberSince!)),
                          style: TextStyle(
                              fontSize: 11, color: secondaryTextColor),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: tertiaryTextColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(AppLocalizations.of(context)!.verified,
            style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.accent)),
      );
}

// ── Stat Chip ─────────────────────────────────────────────────────────────────
// Fix: previously centered icon → value → label vertically stacked, with no
// subtitle. Rewritten to left-align an icon+value row up top, then a bold
// label, then a muted subtitle line below — matching the target mockup's
// "Listings / Posted requests" layout.

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String subtitle;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.5)
                : AppColors.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                const SizedBox(width: 8),
                Text(value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
            const SizedBox(height: 8),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontSize: 14)),
            const SizedBox(height: 1),
            Text(subtitle,
                style: TextStyle(
                  fontSize: 10.5,
                  color: isDark ? AppColors.text2Dark : AppColors.text2Light,
                )),
          ],
        ),
      ),
    );
  }
}

class _YourServicesSection extends StatelessWidget {
  const _YourServicesSection();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CapabilitiesCubit>()..load(),
      child: const _YourServicesCard(),
    );
  }
}

class _YourServicesCard extends StatelessWidget {
  const _YourServicesCard();

  Future<void> _openServices(BuildContext context) async {
    final cubit = context.read<CapabilitiesCubit>();
    await context.push(AppRoutes.accountServices);
    if (context.mounted) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text2 = isDark ? AppColors.text2Dark : AppColors.text2Light;

    return BlocBuilder<CapabilitiesCubit, CapabilitiesState>(
      builder: (context, state) {
        final List<ProviderCapability> allCapabilities =
            state is CapabilitiesLoaded
                ? state.capabilities
                : const <ProviderCapability>[];
        final categoryTypes = state is CapabilitiesLoaded
            ? state.categoryTypes
            : const <String, ProviderCategoryType>{};
        final capabilities = allCapabilities.where((capability) {
          if (capability.isWork &&
              capability.metadata['is_role_active'] == false) {
            return false;
          }
          final categorySlug = capability.categorySlug;
          if (categorySlug == null) return true;
          final selectedIdentity = categoryTypes[categorySlug];
          if (selectedIdentity == null) return true;
          final identity = _accountProviderIdentity(capability, categoryTypes);
          return identity == null || identity == selectedIdentity;
        }).toList();
        final isLoading =
            state is CapabilitiesLoading || state is CapabilitiesInitial;

        int cardCount(Iterable<ProviderCapability> items) {
          final grouped = <String>{};
          var ungrouped = 0;
          for (final capability in items) {
            final identity =
                _accountProviderIdentity(capability, categoryTypes);
            if (identity == null) {
              ungrouped++;
            } else {
              grouped.add('${capability.categorySlug}|${identity.name}');
            }
          }
          return grouped.length + ungrouped;
        }

        final servicesCount = cardCount(capabilities.where((c) => !c.isWork));
        final jobsCount = cardCount(capabilities.where((c) => c.isWork));
        final countSummary = [
          if (servicesCount > 0) l10n.providerSummaryServices(servicesCount),
          if (jobsCount > 0) l10n.providerSummaryJobs(jobsCount),
        ].join(' · ');

        return Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            onTap: () => _openServices(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.handyman_outlined,
                        color: AppColors.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourServices,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        if (isLoading)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else if (state is CapabilitiesError)
                          Text(state.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: text2))
                        else if (capabilities.isEmpty) ...[
                          Text(l10n.zeroServicesAdded,
                              style: TextStyle(fontSize: 12, color: text2)),
                          const SizedBox(height: 2),
                          Text(l10n.providerServicesSubtitle,
                              style: TextStyle(fontSize: 12, color: text2)),
                        ] else ...[
                          Text(countSummary,
                              style: TextStyle(fontSize: 12, color: text2)),
                          const SizedBox(height: 2),
                          Text(
                            capabilities
                                .map((capability) =>
                                    capability.capabilityName ??
                                    capability.capabilitySlug)
                                .join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: text2),
                          ),
                        ],
                        if (!isLoading &&
                            capabilities.isEmpty &&
                            state is! CapabilitiesError)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => _openServices(context),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l10n.addServices),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.only(top: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: AppColors.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!isLoading)
                    Icon(Icons.chevron_right_rounded, color: text2, size: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Trust Panel ───────────────────────────────────────────────────────────────

class _AccountReferralCard extends StatelessWidget {
  const _AccountReferralCard({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ReferralCubit, ReferralState>(
      listener: (context, state) {
        if (state is ReferralLoaded &&
            state.lastAction == ReferralAction.codeCopied) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.referralCodeCopied)),
            );
        }
      },
      builder: (context, state) {
        if (state is ReferralLoading || state is ReferralInitial) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }
        if (state is ReferralError) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(l10n.invitePeopleAndTrackRewards),
              subtitle: Text(state.message),
              trailing: IconButton(
                tooltip: l10n.tryAgain,
                onPressed: () => context.read<ReferralCubit>().load(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
          );
        }

        final dashboard = (state as ReferralLoaded).dashboard;
        return _ReferralSummaryCard(
          dashboard: dashboard,
          onOpen: onOpen,
        );
      },
    );
  }
}

class _ReferralSummaryCard extends StatelessWidget {
  const _ReferralSummaryCard({
    required this.dashboard,
    required this.onOpen,
  });

  final ReferralDashboard dashboard;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final marketer = dashboard.marketer;
    final summary = dashboard.summary;
    final code = marketer.referralCode;
    final earnings =
        '${NumberFormat.decimalPattern().format(summary.totalEarned)} ${summary.currency}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.invitePeopleAndTrackRewards,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.yourReferralCode,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      SelectableText(
                        code.isEmpty ? l10n.codeGenerating : code.toUpperCase(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: code.isEmpty ? 0 : 2,
                        ),
                      ),
                    ],
                  ),
                ),
                if (code.isNotEmpty)
                  IconButton(
                    tooltip: l10n.copyCode,
                    onPressed: () => context.read<ReferralCubit>().copyCode(),
                    icon: const Icon(Icons.copy_rounded),
                  )
                else
                  IconButton(
                    tooltip: l10n.tryAgain,
                    onPressed: () => context.read<ReferralCubit>().load(),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ReferralAccountMetric(
                    label: l10n.totalEarned,
                    value: earnings,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ReferralAccountMetric(
                    label: l10n.qualifiedReferrals,
                    value: '${summary.qualified}',
                    icon: Icons.verified_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: code.isEmpty
                        ? null
                        : () => context.read<ReferralCubit>().shareReferral(),
                    icon: const Icon(Icons.ios_share_rounded, size: 17),
                    label: Text(l10n.shareLink),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onOpen,
                    child: Text(l10n.referralHistory),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralAccountMetric extends StatelessWidget {
  const _ReferralAccountMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 18),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustPanel extends StatelessWidget {
  const _TrustPanel({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final hasScore = profile.trustReliabilityScore != null;
    final scorePct =
        hasScore ? (profile.trustReliabilityScore!.clamp(0, 100)) / 100 : 0.0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              flex: 5,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.shield_outlined,
                        size: 22, color: AppColors.accent),
                    const SizedBox(height: 4),
                    Text(l10n.trustScore,
                        style: TextStyle(
                            fontSize: 9,
                            color: isDark
                                ? AppColors.text2Dark
                                : AppColors.text2Light),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(
                      hasScore ? '${profile.trustReliabilityScore}' : 'New',
                      style: TextStyle(
                          fontSize: hasScore ? 22 : 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFonts.heading),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.completeDealsToBuild,
                      style: TextStyle(
                          fontSize: 8,
                          color: isDark
                              ? AppColors.text3Dark
                              : AppColors.text3Light),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: SizedBox(
                                  height: 4,
                                  child: LinearProgressIndicator(
                                    value: scorePct,
                                    backgroundColor: isDark
                                        ? AppColors.bg3Dark
                                        : AppColors.bg3Light,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            AppColors.accent),
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment(
                                    -1 + 2 * scorePct.clamp(0.0, 1.0), 0),
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(scorePct * 100).round()}%',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.text2Dark
                                  : AppColors.text2Light),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TrustBadgeItem(
                    icon: Icons.star_rounded,
                    color: AppColors.warning,
                    label: profile.trustRatingAvg == null
                        ? l10n.noReviewsYet
                        : '${profile.trustRatingAvg!.toStringAsFixed(1)} (${profile.trustReviewCount})',
                  ),
                  _TrustBadgeItem(
                    icon: Icons.handshake_outlined,
                    color: AppColors.success,
                    label:
                        l10n.successfulDeals(profile.trustCompletedDealsCount),
                  ),
                  _TrustBadgeItem(
                    icon: Icons.repeat_rounded,
                    color: AppColors.accent,
                    label: profile.trustIsRepeatParticipant
                        ? l10n.repeatParticipant
                        : l10n.notRepeatYet,
                  ),
                  _TrustBadgeItem(
                    icon: Icons.phone_iphone_rounded,
                    color: AppColors.success,
                    label: profile.trustPhoneVerified
                        ? l10n.phoneVerified
                        : l10n.phoneNotVerified,
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _TrustBadgeItem extends StatelessWidget {
  const _TrustBadgeItem({
    required this.icon,
    required this.color,
    required this.label,
  });
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      );
}

// ── Subscription Card ─────────────────────────────────────────────────────────

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.profile});
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthBloc>().state;
    final authPlan = authState is AuthAuthenticated
        ? authState.user.subscriptionPlan.name.toLowerCase()
        : null;
    final plan = authPlan ?? profile?.subscriptionPlan ?? 'free';
    final status = profile?.subscriptionStatus ?? 'active';
    final color = _planColor(plan);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.24), width: 1.2),
      ),
      child: Row(children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.workspace_premium_outlined, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                l10n?.planTitle(_planLabel(plan)) ?? '${_planLabel(plan)} Plan',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 2),
            Text(l10n?.nonCustodialAccess ?? 'Non-custodial access',
                style: const TextStyle(fontSize: 11)),
          ]),
        ),
        _StatusPill(label: status.toUpperCase(), color: color),
      ]),
    );
  }

  Color _planColor(String plan) => switch (plan) {
        'lender' => AppColors.accent,
        'pro' => AppColors.purple,
        _ => AppColors.success,
      };

  String _planLabel(String plan) => switch (plan) {
        'lender' => 'Provider',
        'pro' => 'Pro',
        _ => 'Free',
      };
}

// ── Upgrade Button ────────────────────────────────────────────────────────────

class _UpgradeButton extends StatelessWidget {
  const _UpgradeButton({
    required this.onTap,
    required this.label,
  });
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.workspace_premium_outlined, size: 16),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      );
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(
                fontSize: 9, fontWeight: FontWeight.w600, color: color)),
      );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? AppColors.text2Dark : AppColors.text2Light,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              ),
            ),
          ),
          if (trailing != null) ...[trailing!, const SizedBox(width: 6)],
          Icon(
            Icons.chevron_right,
            size: 18,
            color: isDark ? AppColors.text3Dark : AppColors.text3Light,
          ),
        ]),
      ),
    );
  }
}

class _ThemeToggleRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.instance.notifier,
      builder: (context, mode, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            Icon(
              Icons.brightness_6_outlined,
              size: 20,
              color: isDark ? AppColors.text2Dark : AppColors.text2Light,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.textDark : AppColors.textLight,
                ),
              ),
            ),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 5),
              ),
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  tooltip: 'Automatic theme',
                  icon: Icon(Icons.brightness_auto_outlined, size: 14),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  tooltip: 'Light theme',
                  icon: Icon(Icons.light_mode_outlined, size: 14),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  tooltip: 'Dark theme',
                  icon: Icon(Icons.dark_mode_outlined, size: 14),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) => ThemeService.instance.setMode(s.first),
            ),
          ]),
        );
      },
    );
  }
}

/// Small pill badge used to show the active language / currency in the
/// Settings sheet Language row.
class _SettingsBadge extends StatelessWidget {
  const _SettingsBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.accent.withValues(alpha: 0.15)
            : AppColors.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.accent : AppColors.accent,
        ),
      ),
    );
  }
}
