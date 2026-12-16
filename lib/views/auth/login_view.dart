import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/network.dart';
import '../../core/utils/snackbar.dart';
import '../widgets/app_button.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  Future<void> _signIn(BuildContext context) async {
    if (!await hasInternetConnection()) {
      if (context.mounted) {
        await showNoInternetDialog(context, onRetry: () => _signIn(context));
      }
      return;
    }
    if (!context.mounted) return;

    final result = await context.read<AuthController>().signInWithGoogle();
    if (!context.mounted) return;
    switch (result) {
      case AuthResult.failed:
        final online = await hasInternetConnection();
        if (!context.mounted) return;
        if (!online) {
          await showNoInternetDialog(context, onRetry: () => _signIn(context));
        } else {
          showSnackBar(context, AppStrings.signInFailed);
        }
      case AuthResult.cancelled:
        showSnackBar(context, AppStrings.signInCancelled);
      case AuthResult.success:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<AuthController, bool>((c) => c.isLoading);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.loginBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.loginTitle,
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppStrings.welcome,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.brandBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          AppStrings.brand,
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.brandBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Image.asset(
                          AppAssets.loginIllustration,
                          height: 260,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.image_outlined,
                            size: 120,
                            color: AppColors.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton(
                label: AppStrings.continueWithGoogle,
                outlined: true,
                isLoading: isLoading,
                onPressed: () => _signIn(context),
                leading: Image.asset(
                  AppAssets.googleLogo,
                  height: 24,
                  width: 24,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.g_mobiledata, size: 28),
                ),
              ),
              const SizedBox(height: 16),
              const _Terms(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Terms extends StatelessWidget {
  const _Terms();

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(color: AppColors.link);
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
        children: const [
          TextSpan(text: AppStrings.termsPrefix),
          TextSpan(text: AppStrings.terms, style: link),
          TextSpan(text: AppStrings.and),
          TextSpan(text: AppStrings.privacy, style: link),
        ],
      ),
    );
  }
}
