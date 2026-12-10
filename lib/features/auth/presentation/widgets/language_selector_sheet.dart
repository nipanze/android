// lib/features/auth/presentation/widgets/language_selector_sheet.dart
import 'package:flutter/material.dart';
import '../../../../core/services/language_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

/// Shows a bottom sheet allowing the user to switch the app language dynamically.
void showLanguageSelectorSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  final sheetBg = isDark ? const Color(0xFF0F101C) : Colors.white;
  final cardBg = isDark ? const Color(0xFF181928) : const Color(0xFFF1F5F9);
  final cardBorder = isDark ? const Color(0xFF28293D) : const Color(0xFFE2E8F0);
  final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
  final subtitleColor =
      isDark ? const Color(0xFF9E9EB8) : const Color(0xFF64748B);
  const purpleColor = AppColors.accent;

  final currentCode = LanguageService.instance.locale?.languageCode ??
      Localizations.localeOf(context).languageCode;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final l10n =
          AppLocalizations.of(sheetContext) ?? AppLocalizations.of(context)!;
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.82,
        ),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: cardBorder, width: 1),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF2D2D42) : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),

            // Header Text
            Text(
              l10n.selectLanguage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.choosePreferredLanguage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: subtitleColor,
              ),
            ),
            const SizedBox(height: 14),

            // List of languages
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: LanguageService.supportedLanguages.length,
                itemBuilder: (context, index) {
                  final lang = LanguageService.supportedLanguages[index];
                  final isSelected = lang.code == currentCode;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        LanguageService.instance.setLanguage(lang.code);
                        Navigator.of(sheetContext).pop();
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 11),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? purpleColor.withValues(alpha: 0.12)
                              : cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? purpleColor : cardBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              lang.flag,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lang.nativeName,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontFamilyFallback: const [
                                        'Noto Sans Ethiopic',
                                        'Noto Sans Arabic',
                                      ],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                      height: 1.2,
                                    ),
                                  ),
                                  Text(
                                    lang.name,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11.5,
                                      color: subtitleColor,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: purpleColor,
                                size: 22,
                              ),
                          ],
                        ),
                      ),
                    ),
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
