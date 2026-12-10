// lib/features/auth/presentation/pages/register/email_login_screen.dart

import 'package:flutter/material.dart';
import '../../../../../l10n/app_localizations.dart';

import '../../widgets/auth_widgets.dart';
import 'shared.dart';

class EmailLoginScreen extends StatelessWidget {
  const EmailLoginScreen({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.errorMsg,
    required this.onTogglePassword,
    required this.onBack,
    required this.onSubmit,
    required this.onForgotPassword,
    required this.onCreateAccount,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final String? errorMsg;
  final VoidCallback onTogglePassword;
  final VoidCallback onBack;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackHeader(onBack: onBack),
            const SizedBox(height: 16),
            const AuthBrandMark(),
            const SizedBox(height: 28),
            Text(l10n.welcomeBack,
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 26)),
            const SizedBox(height: 6),
            Text(l10n.loginToAccount, style: theme.textTheme.bodyMedium),
            if (errorMsg != null) ...[
              const SizedBox(height: 16),
              ErrorBanner(message: errorMsg!),
            ],
            const SizedBox(height: 28),
            AuthField(
              fieldKey: const Key('email_field'),
              label: l10n.email,
              controller: emailController,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v == null || v.isEmpty) return l10n.authEnterEmail;
                if (!v.contains('@')) return l10n.authEmailInvalid;
                return null;
              },
            ),
            const SizedBox(height: 14),
            AuthField(
              fieldKey: const Key('password_field'),
              label: l10n.password,
              controller: passwordController,
              icon: Icons.lock_outline_rounded,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onSubmit(),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 17,
                ),
                onPressed: onTogglePassword,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return l10n.authPasswordRequired;
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onForgotPassword,
                child: Text(l10n.forgotPassword),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : onSubmit,
              child: isLoading ? const ButtonLoader() : Text(l10n.logIn),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Divider(color: theme.dividerColor)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(l10n.authNewHere, style: theme.textTheme.bodySmall),
              ),
              Expanded(child: Divider(color: theme.dividerColor)),
            ]),
            const SizedBox(height: 16),
            AuthSecondaryButton(
              label: l10n.authCreateAccountCTA,
              onPressed: onCreateAccount,
            ),
            const SizedBox(height: 28),
            Text(
              l10n.authFundsDisclaimer,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Country Selection Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────
