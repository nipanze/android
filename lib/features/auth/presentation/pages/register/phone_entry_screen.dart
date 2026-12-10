// lib/features/auth/presentation/pages/register/phone_entry_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/country_constants.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../referrals/presentation/cubit/referral_cubit.dart';
import 'shared.dart';

class PhoneEntryScreen extends StatelessWidget {
  const PhoneEntryScreen({
    super.key,
    required this.formKey,
    required this.selectedCountry,
    required this.controller,
    required this.referralCodeController,
    required this.referralValidation,
    required this.isLoading,
    required this.onCountryTap,
    this.canSelectCountry = true,
    required this.onBack,
    required this.onNext,
  });

  final GlobalKey<FormState> formKey;
  final CountryInfo selectedCountry;
  final TextEditingController controller;
  final TextEditingController referralCodeController;
  final ReferralCodeValidationState referralValidation;
  final bool isLoading;
  final VoidCallback onCountryTap;
  final bool canSelectCountry;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = theme.colorScheme.onSurfaceVariant;
    final fieldBgColor = theme.colorScheme.surfaceContainerHighest;
    final cardBgColor = theme.colorScheme.surface;
    final cardBorderColor = theme.colorScheme.outline;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - 32,
            ),
            child: IntrinsicHeight(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ── Header: Back button + 3-step progress bar ────────────────
                    StepProgressHeader(onBack: onBack, currentStep: 1),
                    const SizedBox(height: 36),

                    // ── Titles ─────────────────────────────────────────────────
                    Text(
                      l10n.enterPhoneTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.enterPhoneSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // ── Phone Input Field Card ─────────────────────────────────
                    Container(
                      decoration: BoxDecoration(
                        color: fieldBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cardBorderColor),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Row(
                        children: [
                          // Country selector chip
                          GestureDetector(
                            onTap: canSelectCountry ? onCountryTap : null,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    selectedCountry.flag,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    selectedCountry.dialCode,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: titleColor,
                                    ),
                                  ),
                                  if (canSelectCountry) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 20,
                                      color: subtitleColor,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          // Vertical divider line
                          Container(
                            height: 28,
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: cardBorderColor,
                          ),
                          // Phone input
                          Expanded(
                            child: TextFormField(
                              controller: controller,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: titleColor,
                              ),
                              onFieldSubmitted: (_) => onNext(),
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
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                hintText: '7XXXXXXXX',
                                hintStyle: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 16,
                                  color: theme.brightness == Brightness.dark
                                      ? AppColors.text3Dark
                                      : AppColors.text3Light,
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
                    ),
                    const SizedBox(height: 20),

                    // Referral codes are shown on the first signup step so
                    // invited users can add one before phone verification.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.referralCodeOptionalLabel,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.referralCodeSubtitle,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: subtitleColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: referralCodeController,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[A-Za-z0-9-]'),
                        ),
                        LengthLimitingTextInputFormatter(32),
                      ],
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: titleColor,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: fieldBgColor,
                        hintText: l10n.referralCodeHint,
                        prefixIcon: Icon(
                          Icons.campaign_outlined,
                          color: subtitleColor,
                          size: 19,
                        ),
                        suffixIcon: _referralSuffix(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: cardBorderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: cardBorderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.accent,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    if (referralValidation.status !=
                        ReferralValidationStatus.initial) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          switch (referralValidation.status) {
                            ReferralValidationStatus.validating =>
                              l10n.referralChecking,
                            ReferralValidationStatus.valid =>
                              l10n.referralAccepted,
                            ReferralValidationStatus.invalid =>
                              l10n.authReferralInvalid,
                            ReferralValidationStatus.error =>
                              l10n.authGenericFailure,
                            ReferralValidationStatus.initial => '',
                          },
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            color: switch (referralValidation.status) {
                              ReferralValidationStatus.valid =>
                                AppColors.success,
                              ReferralValidationStatus.invalid ||
                              ReferralValidationStatus.error =>
                                AppColors.danger,
                              _ => subtitleColor,
                            },
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // ── Security Callout Card ──────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.accentLight,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.phoneSafeTitle,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.phoneSafeSubtitle,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    color: subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 24),

                    // ── Primary Action Button ─────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              AppColors.accent.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? const ButtonLoader()
                            : Text(
                                l10n.sendCode,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget? _referralSuffix(BuildContext context) {
    return switch (referralValidation.status) {
      ReferralValidationStatus.validating => const Padding(
          padding: EdgeInsets.all(14),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ReferralValidationStatus.valid => const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.success,
        ),
      ReferralValidationStatus.invalid ||
      ReferralValidationStatus.error =>
        const Icon(Icons.error_outline_rounded, color: AppColors.danger),
      ReferralValidationStatus.initial => Icon(
          Icons.campaign_outlined,
          color: Theme.of(context)
              .colorScheme
              .onSurfaceVariant
              .withValues(alpha: 0.4),
        ),
    };
  }
}

// ── 2. OTP ────────────────────────────────────────────────────────────────────
