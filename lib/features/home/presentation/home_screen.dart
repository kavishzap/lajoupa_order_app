import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/printing/print_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/app_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoggingOut = false;

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Log out?'),
          content: const Text(
            'You will need to sign in again to access the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await _logout();
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);

    try {
      final userId = context.authService.userId;
      final mpinService = context.mpinService;
      context.appSession.lock();

      await context.authService.signOut(clearLocalUser: true);

      if (userId != null) {
        await mpinService.clearMpin(userId);
        await mpinService.clearPendingMpin();
      }

      if (!mounted) return;
      context.goToLogin();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lajoupa Order'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Dashboard',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Open cash drawer',
                    onPressed: () => openCashDrawer(context),
                    icon: const Icon(Icons.point_of_sale_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a section to get started',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              Expanded(
                child: Column(
                  children: [
                    _HomeCard(
                      title: 'Start Order',
                      subtitle: 'Create a new customer order',
                      icon: Icons.add_shopping_cart_rounded,
                      iconBackground: AppColors.accentSoft,
                      iconColor: AppColors.accent,
                      onTap: () => context.goToMenu(),
                    ),
                    const SizedBox(height: 16),
                    _HomeCard(
                      title: 'View Orders',
                      subtitle: 'Browse and manage existing orders',
                      icon: Icons.receipt_long_rounded,
                      iconBackground: AppColors.infoSoft,
                      iconColor: AppColors.info,
                      onTap: () => context.goToOrders(),
                    ),
                    const SizedBox(height: 16),
                    _HomeCard(
                      title: 'Kitchen App',
                      subtitle: 'Track and complete pending orders',
                      icon: Icons.soup_kitchen_rounded,
                      iconBackground: AppColors.kitchenSoft,
                      iconColor: AppColors.kitchen,
                      onTap: () => context.goToKitchen(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Logout',
                variant: AppButtonVariant.danger,
                isLoading: _isLoggingOut,
                onPressed: _isLoggingOut ? null : _confirmLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            width: double.infinity,
            decoration: AppDecorations.card(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: AppDecorations.iconTile(iconBackground),
                  child: Icon(icon, size: 28, color: iconColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: iconColor,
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
