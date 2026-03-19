import 'package:flutter/material.dart';

import '../theme.dart';

class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.level});

  final String level;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.riskColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level[0].toUpperCase() + level.substring(1),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

