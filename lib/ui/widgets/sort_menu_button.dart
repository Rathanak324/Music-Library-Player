import 'package:flutter/material.dart';

enum LibrarySortOption { newest, oldest, aToZ, zToA }

String librarySortLabel(LibrarySortOption option) {
  switch (option) {
    case LibrarySortOption.newest:
      return 'Newest added';
    case LibrarySortOption.oldest:
      return 'Oldest added';
    case LibrarySortOption.aToZ:
      return 'A-Z';
    case LibrarySortOption.zToA:
      return 'Z-A';
  }
}

class SortMenuButton extends StatelessWidget {
  const SortMenuButton({
    super.key,
    required this.selectedOption,
    required this.onSelected,
  });

  final LibrarySortOption selectedOption;
  final ValueChanged<LibrarySortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: PopupMenuButton<LibrarySortOption>(
          initialValue: selectedOption,
          onSelected: onSelected,
          itemBuilder: (_) => LibrarySortOption.values
              .map(
                (option) => PopupMenuItem(
                  value: option,
                  child: Text(librarySortLabel(option)),
                ),
              )
              .toList(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune, color: colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  librarySortLabel(selectedOption),
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}