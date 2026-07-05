import 'package:flutter/material.dart';

/// Placeholder for future add-on modifiers (extra cheese, size, etc.).
class AddOnsSection extends StatelessWidget {
  const AddOnsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add-ons', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Add-on options will appear here soon.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
