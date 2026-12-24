import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AbbreviationBox extends StatelessWidget {
  const AbbreviationBox({
    super.key,
    required this.title,
    this.size = 48,
    this.borderRadius = 8,
    this.isHighlighted = false,
  });

  final String title;
  final double size;
  final double borderRadius;
  final bool isHighlighted;

  String _abbreviate(String input) {
    final words = input
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return '';
    if (words.length == 1) return words.first[0].toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.surfaceBox,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isHighlighted ? AppTheme.primary : AppTheme.border,
          width: isHighlighted ? 1.5 : 1,
        ),
      ),
      child: Text(
        _abbreviate(title),
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: isHighlighted ? AppTheme.primary : AppTheme.textPrimary,
        ),
      ),
    );
  }
}
