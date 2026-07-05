import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_brand_logo.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/mpin_input.dart';

class MpinLoginScreen extends StatefulWidget {
  const MpinLoginScreen({super.key});

  @override
  State<MpinLoginScreen> createState() => _MpinLoginScreenState();
}

class _MpinLoginScreenState extends State<MpinLoginScreen> {
  final _mpinController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  String? _displayEmail;

  @override
  void initState() {
    super.initState();
    _mpinController.addListener(() => setState(() {}));
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final authService = context.authService;
    final email =
        authService.userEmail ?? await authService.savedEmail();

    if (!mounted) return;
    setState(() => _displayEmail = email);
  }

  @override
  void dispose() {
    _mpinController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_mpinController.text.length != 4) {
      setState(() => _errorMessage = 'MPIN must be 4 digits');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = context.authService;
      final mpinService = context.mpinService;

      final userId =
          authService.userId ?? await authService.savedUserId();

      if (userId == null) {
        if (!mounted) return;
        context.goToLogin();
        return;
      }

      final isValid = await mpinService.verifyMpin(
        userId,
        _mpinController.text,
      );

      if (!mounted) return;

      if (!isValid) {
        setState(() {
          _errorMessage = 'Incorrect MPIN. Please try again.';
          _mpinController.clear();
        });
        return;
      }

      final sessionValid = await authService.ensureValidSession();

      if (!mounted) return;

      if (sessionValid) {
        context.goToHome();
      } else {
        setState(() {
          _errorMessage =
              'Your session expired. Sign in with your password to continue.';
        });
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        if (!mounted) return;
        context.goToLogin();
      }
    } catch (_) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _forgotMpin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      context.appSession.lock();

      final authService = context.authService;
      final mpinService = context.mpinService;
      final userId =
          authService.userId ?? await authService.savedUserId();

      if (userId != null) {
        await mpinService.clearMpin(userId);
        await mpinService.clearPendingMpin();
      }

      await authService.signOut(clearLocalUser: false);

      if (!mounted) return;
      context.goToLogin();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not reset MPIN. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _switchAccount() async {
    context.appSession.lock();
    await context.authService.signOut(clearLocalUser: true);
    if (!mounted) return;
    context.goToLogin();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = _displayEmail;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 48),
                      const Center(
                        child: AppBrandLogo(size: 72, borderRadius: 18),
                      ),
                      const SizedBox(height: 24),
              Text(
                'Welcome back',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              if (email != null) ...[
                const SizedBox(height: 8),
                Text(
                  email,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Enter your MPIN to continue',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              MpinInput(
                controller: _mpinController,
                autofocus: true,
                onCompleted: _verify,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              AppButton(
                label: 'Unlock',
                isLoading: _isLoading,
                onPressed: _verify,
                isEnabled: _mpinController.text.length == 4,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _isLoading ? null : _forgotMpin,
                child: const Text('Forgot MPIN?'),
              ),
              const Spacer(),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _isLoading ? null : _switchAccount,
                child: const Text('Use a different account'),
              ),
              const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
