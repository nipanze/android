import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/entities/provider_category_type.dart';

@immutable
class ProviderIdentityTheme {
  const ProviderIdentityTheme({
    required this.accent,
    required this.selectionBackground,
  });

  final Color accent;
  final Color selectionBackground;

  static ProviderIdentityTheme resolve(ProviderCategoryType? identity) {
    final accent = identity == ProviderCategoryType.individual
        ? AppColors.accent
        : AppColors.proPurple;
    return ProviderIdentityTheme(
      accent: accent,
      selectionBackground: accent.withValues(alpha: 0.08),
    );
  }

  static ProviderIdentityTheme fromAccountIdentity(Object? identity) {
    return resolve(ProviderCategoryType.fromValue(identity));
  }
}
