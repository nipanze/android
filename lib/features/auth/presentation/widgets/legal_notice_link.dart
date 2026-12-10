import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../../../../l10n/app_localizations.dart';

/// Makes the welcome screen's legal notice open the localized policy details.
class LegalNoticeLink extends StatelessWidget {
  const LegalNoticeLink({super.key, required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final termsLabel = l10n.accountTermsTitle == 'Terms of Service'
        ? 'Terms of Use'
        : l10n.accountTermsTitle;
    final privacyLabel = l10n.accountPrivacyTitle;
    final termsIndex = text.indexOf(termsLabel);
    final privacyIndex = text.indexOf(privacyLabel);
    if (termsIndex < 0 || privacyIndex < 0) {
      return Text(text, textAlign: TextAlign.center, style: style);
    }

    void openLegal() => showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.legal),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.accountTermsTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(l10n.accountTermsBody),
                  const SizedBox(height: 12),
                  Text(l10n.accountPrivacyTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(l10n.accountPrivacyBody),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        );

    final linkStyle = style.copyWith(color: Colors.lightBlueAccent);
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, termsIndex)),
          TextSpan(
              text: termsLabel,
              style: linkStyle,
              recognizer: _TapRecognizer(openLegal)),
          TextSpan(
              text:
                  text.substring(termsIndex + termsLabel.length, privacyIndex)),
          TextSpan(
              text: privacyLabel,
              style: linkStyle,
              recognizer: _TapRecognizer(openLegal)),
          TextSpan(text: text.substring(privacyIndex + privacyLabel.length)),
        ],
      ),
    );
  }
}

class _TapRecognizer extends TapGestureRecognizer {
  _TapRecognizer(VoidCallback onTap) {
    this.onTap = onTap;
  }
}
