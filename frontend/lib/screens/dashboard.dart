import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dashboard_summary.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/risk_badge.dart';
import '../widgets/shimmer_box.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  final ApiService _apiService = ApiService();
  bool _refreshing = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  Future<void> _refresh() async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      final history = await _apiService.fetchHistory();
      if (!mounted) return;
      await AppStateScope.of(context).mergeHistory(history);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppStateScope.of(context);
    final summary = state.dashboard;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          _SafetyHero(summary: summary),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Daily scans',
                  value: '${summary.dailyScans}',
                  subtitle: 'Scans completed today',
                  icon: Icons.radar_rounded,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatCard(
                  title: 'Threats detected',
                  value: '${summary.threatsDetected}',
                  subtitle: 'Suspicious results found',
                  icon: Icons.warning_amber_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Safety score',
                  value: '${summary.safetyScore}',
                  subtitle: 'Higher is calmer',
                  icon: Icons.favorite_outline_rounded,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatCard(
                  title: 'Streak',
                  value: '${summary.streak}d',
                  subtitle: 'Consecutive scan days',
                  icon: Icons.local_fire_department_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.softCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent activity', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Pull down to refresh from the backend at any time.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (_refreshing) ...[
                  const ShimmerBox(height: 72, widthFactor: 1),
                  const SizedBox(height: 12),
                  const ShimmerBox(height: 72, widthFactor: 1),
                ] else if (summary.recentScans.isEmpty)
                  Text(
                    'No scans yet. Run your first link or message check to start building the dashboard.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  )
                else
                  ...summary.recentScans.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor:
                                AppTheme.riskColor(item.riskLevel).withOpacity(0.14),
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat('MMM d, h:mm a').format(item.createdAt),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          RiskBadge(level: item.riskLevel),
                        ],
                      ),
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.danger,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyHero extends StatelessWidget {
  const _SafetyHero({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final progress = summary.safetyScore / 100;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.softCardDecoration(),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 118,
                    height: 118,
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppTheme.primary.withOpacity(0.1),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${summary.safetyScore}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text('safety', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your digital safety pulse',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  summary.safetyScore >= 75
                      ? 'Things look steady today. Keep scanning unfamiliar links before opening them.'
                      : 'A few scans looked risky. Slow down around urgent requests or unusual login prompts.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

