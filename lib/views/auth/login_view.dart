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
        child: OrientationBuilder(
          builder: (context, orientation) {
            return LayoutBuilder(
              builder: (context, constraints) {
                if (orientation == Orientation.landscape) {
                  return _buildLandscape(
                    context,
                    constraints,
                    textTheme,
                    isLoading,
                  );
                }
                return _buildPortrait(
                  context,
                  constraints,
                  textTheme,
                  isLoading,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPortrait(
    BuildContext context,
    BoxConstraints constraints,
    TextTheme textTheme,
    bool isLoading,
  ) {
    final imageHeight = (constraints.maxHeight * 0.34).clamp(130.0, 260.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.loginTitle,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BrandHeader(textTheme: textTheme),
                    SizedBox(height: constraints.maxHeight < 600 ? 16 : 32),
                    _Illustration(height: imageHeight),
                  ],
                ),
              ),
            ),
          ),
          _GoogleSignInButton(
            isLoading: isLoading,
            onPressed: () => _signIn(context),
          ),
          const SizedBox(height: 14),
          const _Terms(),
        ],
      ),
    );
  }

  Widget _buildLandscape(
    BuildContext context,
    BoxConstraints constraints,
    TextTheme textTheme,
    bool isLoading,
  ) {
    final imageHeight = (constraints.maxHeight * 0.48).clamp(110.0, 200.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BrandHeader(textTheme: textTheme),
                    const SizedBox(height: 16),
                    _Illustration(height: imageHeight),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.loginTitle,
                        style: textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      _GoogleSignInButton(
                        isLoading: isLoading,
                        onPressed: () => _signIn(context),
                      ),
                      const SizedBox(height: 14),
                      const _Terms(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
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
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.loginIllustration,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const Icon(
        Icons.image_outlined,
        size: 100,
        color: AppColors.border,
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppStrings.continueWithGoogle,
      outlined: true,
      isLoading: isLoading,
      onPressed: onPressed,
      leading: Image.asset(
        AppAssets.googleLogo,
        height: 24,
        width: 24,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.g_mobiledata, size: 28),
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
