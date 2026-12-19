// lib/features/auth/presentation/pages/login_page.dart
//
// Dedicated Login Page — matching the theme background of the registration mockup.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/language_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/auth_repository.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_widgets.dart' show localizeAuthError;
import '../widgets/language_selector_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late CountryInfo _country;
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController(text: 'Test1234!');
  bool _obscurePassword = true;
  List<CountryInfo> _activeCountries = [EastAfricaCountries.defaultCountry];
  StreamSubscription<List<CountryInfo>>? _countrySubscription;

  bool _rememberMe = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _country = EastAfricaCountries.findByLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    for (final c in [_phoneCtrl, _passwordCtrl]) {
      c.addListener(() => setState(() {}));
    }
    _loadActiveCountries();
    _countrySubscription =
        getIt<AuthRepository>().watchActiveCountries().listen(
              _applyActiveCountries,
              onError: (Object error) {},
            );
  }

  void _applyActiveCountries(List<CountryInfo> countries) {
    if (!mounted || countries.isEmpty) return;
    setState(() {
      _activeCountries = countries;
      if (!countries.any((country) => country.code == _country.code)) {
        _country = countries.first;
      }
    });
  }

  Future<void> _loadActiveCountries() async {
    try {
      final countries = await getIt<AuthRepository>().getActiveCountries();
      if (!mounted) return;
      setState(() {
        _activeCountries = countries;
        if (!countries.any((country) => country.code == _country.code)) {
          _country = countries.first;
        }
      });
    } catch (_) {
      // Keep login usable with the backend's primary market if availability
      // cannot be loaded.
    }
  }

  @override
  void dispose() {
    _countrySubscription?.cancel();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    return _phoneCtrl.text.trim().length >= 7 && _passwordCtrl.text.isNotEmpty;
  }

  void _submit() {
    if (!_canSubmit || !(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(AuthPhoneSignInRequested(
          phone: '${_country.dialCode}${_phoneCtrl.text.trim()}',
          password: _passwordCtrl.text,
        ));
  }

  Future<void> _pickCountry() async {
    if (_activeCountries.length < 2) return;
    final picked = await showModalBottomSheet<CountryInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountrySheet(countries: _activeCountries),
    );
    if (picked != null && mounted) setState(() => _country = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cardBg = theme.colorScheme.surface;
    final inputBg = theme.colorScheme.surfaceContainerHighest;
    final cardBorder = theme.colorScheme.outline;
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor =
        theme.textTheme.bodyMedium?.color ?? theme.colorScheme.onSurfaceVariant;
    final hintColor = theme.hintColor;
    const purpleColor = AppColors.accent;

    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) context.go(AppRoutes.marketplace);
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final errorMsg = state is AuthError
              ? localizeAuthError(l10n, state.message)
              : null;

          return SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),

                    // ── Header Row: Back arrow + Language Chip ───────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_new_rounded,
                              size: 20, color: titleColor),
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.welcome),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        // Language Selector Chip
                        ValueListenableBuilder<Locale?>(
                          valueListenable: LanguageService.instance.notifier,
                          builder: (context, _, __) {
                            final currentLang =
                                LanguageService.instance.currentLanguage;
                            return GestureDetector(
                              onTap: () => showLanguageSelectorSheet(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: cardBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(currentLang.flag,
                                        style: const TextStyle(fontSize: 14)),
                                    const SizedBox(width: 4),
                                    Text(
                                      currentLang.code.toUpperCase(),
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: subtitleColor,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // ── Title ──────────────────────────────────────────────
                    Text(
                      l10n.welcomeBack,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.loginToAccount,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Error banner ──────────────────────────────────────
                    if (errorMsg != null) ...[
                      _ErrorBanner(message: errorMsg),
                      const SizedBox(height: 16),
                    ],

                    // ── Input fields ──────────────────────────────────────
                    _buildPhoneField(inputBg, cardBorder, titleColor,
                        subtitleColor, hintColor, l10n),
                    const SizedBox(height: 12),

                    _buildPasswordField(
                        inputBg, cardBorder, titleColor, hintColor, l10n),
                    const SizedBox(height: 18),

                    // ── Remember me + Forgot ───────────────────────────────
                    Row(
                      children: [
                        _Checkbox(
                          value: _rememberMe,
                          borderColor: cardBorder,
                          activeColor: purpleColor,
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? false),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.rememberMe,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: subtitleColor,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.resetPassword),
                          child: Text(
                            l10n.forgotPassword,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: purpleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // ── Login button ──────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: (_canSubmit && !isLoading) ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purpleColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              purpleColor.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                l10n.logIn,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Sign up footer ─────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.dontHaveAccount,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: subtitleColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.register),
                          child: Text(
                            l10n.signUp,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: purpleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Phone field ──────────────────────────────────────────────────────────
  Widget _buildPhoneField(Color cardBg, Color cardBorder, Color titleColor,
      Color subtitleColor, Color hintColor, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Row(
        children: [
          GestureDetector(
            onTap: _pickCountry,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_country.flag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Text(
                    _country.dialCode,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (_activeCountries.length > 1) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        size: 16, color: subtitleColor),
                  ],
                ],
              ),
            ),
          ),
          Container(
              height: 22,
              width: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(horizontal: 10)),
          Expanded(
            child: TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: titleColor,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                hintText: '7XXXXXXXX',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: hintColor,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().length < 7) {
                  return l10n.authPhoneInvalid;
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Password field ────────────────────────────────────────────────────────
  Widget _buildPasswordField(Color cardBg, Color cardBorder, Color titleColor,
      Color hintColor, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: hintColor),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              key: const Key('password_field'),
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: titleColor,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                hintText: l10n.password,
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: hintColor,
                ),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? l10n.authPasswordRequired : null,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            child: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 18,
              color: hintColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small checkbox widget
// ─────────────────────────────────────────────────────────────────────────────
class _Checkbox extends StatelessWidget {
  const _Checkbox({
    required this.value,
    required this.borderColor,
    required this.activeColor,
    required this.onChanged,
  });

  final bool value;
  final Color borderColor;
  final Color activeColor;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: Checkbox(
        value: value,
        onChanged: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: borderColor, width: 1.5),
        activeColor: activeColor,
        checkColor: Colors.white,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error banner
// ─────────────────────────────────────────────────────────────────────────────
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.danger, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Country selector bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.countries});
  final List<CountryInfo> countries;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  final _searchCtrl = TextEditingController();
  late List<CountryInfo> _filtered = widget.countries;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _filter(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _filtered = widget.countries
          .where((c) =>
              c.name.toLowerCase().contains(lower) ||
              c.dialCode.contains(lower))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final showSearch = widget.countries.length >= 5;
    final compact = !showSearch;
    return DraggableScrollableSheet(
      initialChildSize: compact ? 0.28 : 0.65,
      maxChildSize: 0.9,
      minChildSize: compact ? 0.28 : 0.4,
      builder: (_, scroll) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(l10n.authSelectCountry,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              if (showSearch)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _filter,
                    decoration: InputDecoration(
                      hintText: l10n.authSearchCountry,
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      isDense: true,
                    ),
                  ),
                ),
              if (showSearch) const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  itemCount: _filtered.length,
                  itemBuilder: (context, i) {
                    final c = _filtered[i];
                    return ListTile(
                      leading:
                          Text(c.flag, style: const TextStyle(fontSize: 26)),
                      title: Text(c.name,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500)),
                      subtitle:
                          Text(c.dialCode, style: theme.textTheme.bodySmall),
                      trailing: Text(c.currency,
                          style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.accentDark,
                              fontWeight: FontWeight.w600)),
                      onTap: () => Navigator.of(context).pop(c),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
