import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/scan_result.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/risk_badge.dart';
import '../widgets/scan_result_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _apiService = ApiService();

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    try {
      final history = await _apiService.fetchHistory();
      if (!mounted) return;
      await AppStateScope.of(context).mergeHistory(history);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppStateScope.of(context);
    final history = state.history;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: history.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
              children: [
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: AppTheme.softCardDecoration(),
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          gradient: AppTheme.heroGradient,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.history_toggle_off_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'No scans saved yet',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your recent link and message checks will appear here with full explanations and quick feedback controls.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return GestureDetector(
                  onTap: () => _showDetails(context, item),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.softCardDecoration(),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              AppTheme.riskColor(item.riskLevel).withOpacity(0.12),
                          child: Icon(
                            item.scanType == 'link'
                                ? Icons.link_rounded
                                : Icons.sms_outlined,
                            color: AppTheme.riskColor(item.riskLevel),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.inputValue,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat('MMM d, yyyy - h:mm a').format(item.createdAt),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            RiskBadge(level: item.riskLevel),
                            const SizedBox(height: 8),
                            Text(
                              '${item.score}/100',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDetails(BuildContext context, ScanResult result) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.88,
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Center(
                  child: Container(
                    width: 56,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ScanResultCard(
                  result: result,
                  onFeedback: (verdict) async {
                    await AppStateScope.of(context).recordFeedback(result.id, verdict);
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
