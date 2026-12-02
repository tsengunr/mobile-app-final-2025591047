import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.label,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelSmall),

        const SizedBox(height: AppTheme.spaceXs),

        Text(title, style: textTheme.headlineMedium),

        const SizedBox(height: AppTheme.spaceXs),

        Text(subtitle, style: textTheme.bodySmall),
      ],
    );
  }
}
