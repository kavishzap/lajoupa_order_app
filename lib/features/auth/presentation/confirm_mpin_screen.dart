import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_brand_logo.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/mpin_input.dart';

class ConfirmMpinScreen extends StatefulWidget {
  const ConfirmMpinScreen({super.key, this.pendingMpin});

  /// The MPIN entered on the create screen, passed via the router.
  final String? pendingMpin;

  @override
  State<ConfirmMpinScreen> createState() => _ConfirmMpinScreenState();
}

class _ConfirmMpinScreenState extends State<ConfirmMpinScreen> {
  final _mpinController = TextEditingController();

  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _mpinController.addListener(() => setState(() {}));

    // No pending MPIN means this screen was reached directly — start over.
    if (widget.pendingMpin == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.goToCreateMpin();
      });
    }
  }

  @override
  void dispose() {
    _mpinController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final pending = widget.pendingMpin;
    if (pending == null) return;

    final error = AuthValidators.confirmMpin(_mpinController.text, pending);

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _mpinController.clear();
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = context.authService.userId;
      if (userId == null) {
        setState(() => _errorMessage = 'Session expired. Please sign in again.');
        return;
      }

      final mpinService = context.mpinService;
      final authService = context.authService;
      await mpinService.saveMpin(userId, _mpinController.text);
      await mpinService.clearPendingMpin();

      final email = authService.userEmail;
      if (email != null) {
        await authService.localUserService.saveUser(
          userId: userId,
          email: email,
        );
      }

      if (!mounted) return;
      context.goToHome();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not save MPIN. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.pendingMpin == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm MPIN'),
      ),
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
                      const SizedBox(height: 40),
                      const Center(
                        child: AppBrandLogo(size: 72, borderRadius: 20),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Confirm your MPIN',
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Re-enter your 4-digit PIN to confirm.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      MpinInput(
                        controller: _mpinController,
                        autofocus: true,
                        onCompleted: _confirm,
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
                      const Spacer(),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Confirm MPIN',
                        isLoading: _isLoading,
                        onPressed: _confirm,
                        isEnabled: _mpinController.text.length == 4,
                      ),
                      const SizedBox(height: 24),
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
