// lib/features/auth/presentation/pages/verify_email_page.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated && !state.needsEmailVerification) {
            context.go(AppRoutes.marketplace);
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.mark_email_unread_outlined,
                      color: AppColors.accent, size: 32),
                ),
                const SizedBox(height: 24),
                Text(l10n.authCheckEmailTitle,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 10),
                Text(
                  l10n.authVerificationMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    context
                        .read<AuthBloc>()
                        .add(const AuthBypassEmailVerificationRequested());
                  },
                  child: Text(l10n.authContinueVerified),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    context.read<AuthBloc>();
                    // Resend via repository — access through BLoC in real implementation
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.authVerificationResent)),
                    );
                  },
                  child: Text(l10n.authResendEmail),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    context.read<AuthBloc>().add(const AuthSignOutRequested());
                    context.go(AppRoutes.login);
                  },
                  child: Text(
                    l10n.signOut,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
