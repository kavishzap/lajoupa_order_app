import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/menu_cubit.dart';
import '../bloc/menu_state.dart';

class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({super.key, required this.state});

  final MenuState state;

  @override
  Widget build(BuildContext context) {
    final categories = state.menuCategories
        .map((category) => category.categoryName)
        .toList()
      ..sort(
        (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
      );

    final labels = ['All', ...categories];

    final selected = labels.contains(state.selectedCategory)
        ? state.selectedCategory
        : 'All';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DropdownButtonFormField<String>(
        value: selected,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Category',
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: labels
            .map(
              (label) => DropdownMenuItem<String>(
                value: label,
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (value == null) return;
          context.read<MenuCubit>().selectCategory(value);
        },
      ),
    );
  }
}
