import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/scan_result.dart';
import '../theme.dart';
import 'pressable_button.dart';
import 'risk_badge.dart';

class ScanResultCard extends StatelessWidget {
  const ScanResultCard({
    super.key,
    required this.result,
    required this.onFeedback,
  });

  final ScanResult result;
  final ValueChanged<String> onFeedback;

  @override
  Widget build(BuildContext context) {
    final riskColor = AppTheme.riskColor(result.riskLevel);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.softCardDecoration(
        color: riskColor.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.scanType == 'link' ? 'Link scan result' : 'Message scan result',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    RiskBadge(level: result.riskLevel),
                  ],
                ),
              ),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${result.score}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: riskColor,
                          ),
                    ),
                    Text('score', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            result.inputValue,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(
            result.explanation,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (result.classification != null || result.confidence != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (result.classification != null)
                  _MetaPill(label: 'Class', value: result.classification!),
                if (result.confidence != null)
                  _MetaPill(
                    label: 'Confidence',
                    value: '${(result.confidence! * 100).toStringAsFixed(0)}%',
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Signals used',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: result.sources
                .map(
                  (source) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(source.source, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${source.verdict} - ${source.score.toStringAsFixed(0)} pts',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Scanned ${DateFormat('MMM d, yyyy - h:mm a').format(result.createdAt)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Text(
            'Was this result helpful?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PressableButton(
                  label: result.feedback == 'correct' ? 'Marked correct' : 'Correct',
                  icon: Icons.thumb_up_alt_outlined,
                  variant: ButtonVariant.secondary,
                  onPressed: () => onFeedback('correct'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PressableButton(
                  label: result.feedback == 'wrong' ? 'Marked wrong' : 'Wrong',
                  icon: Icons.thumb_down_alt_outlined,
                  variant: ButtonVariant.secondary,
                  onPressed: () => onFeedback('wrong'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
