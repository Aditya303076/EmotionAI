/// Purpose: Provides a compact metric display widget for live recognition status.
library;

import 'package:flutter/material.dart';

/// Displays a label-value metric pair with consistent styling.
class StatusMetric extends StatelessWidget {
  /// Creates a status metric widget.
  const StatusMetric({required this.label, required this.value, super.key});

  /// Metric label.
  final String label;

  /// Metric value.
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(label, style: textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: textTheme.titleMedium),
        ],
      ),
    );
  }
}
