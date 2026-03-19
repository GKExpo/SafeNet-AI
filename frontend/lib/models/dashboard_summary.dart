import 'scan_result.dart';

class DashboardSummary {
  DashboardSummary({
    required this.dailyScans,
    required this.threatsDetected,
    required this.safetyScore,
    required this.streak,
    required this.recentScans,
  });

  final int dailyScans;
  final int threatsDetected;
  final int safetyScore;
  final int streak;
  final List<ScanResult> recentScans;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      dailyScans: json['daily_scans'] as int? ?? 0,
      threatsDetected: json['threats_detected'] as int? ?? 0,
      safetyScore: json['safety_score'] as int? ?? 100,
      streak: json['streak'] as int? ?? 0,
      recentScans: ((json['recent_scans'] as List<dynamic>?) ?? [])
          .map((item) => ScanResult.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  factory DashboardSummary.fromHistory(List<ScanResult> history) {
    final now = DateTime.now();
    final todayItems = history.where(
      (item) =>
          item.createdAt.year == now.year &&
          item.createdAt.month == now.month &&
          item.createdAt.day == now.day,
    );
    final threatCount = history.where((item) => item.riskLevel != 'safe').length;
    final recent = history.take(5).toList();
    final score = history.isEmpty
        ? 100
        : (history
                    .take(20)
                    .map((item) => 100 - item.score)
                    .reduce((a, b) => a + b) /
                history.take(20).length)
            .round()
            .clamp(10, 100);
    return DashboardSummary(
      dailyScans: todayItems.length,
      threatsDetected: threatCount,
      safetyScore: score,
      streak: _calculateStreak(history),
      recentScans: recent,
    );
  }

  static int _calculateStreak(List<ScanResult> history) {
    if (history.isEmpty) return 0;
    final scanDays = history
        .map((item) => DateTime(item.createdAt.year, item.createdAt.month, item.createdAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    var streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    for (final day in scanDays) {
      if (day == cursor) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (day == cursor.subtract(const Duration(days: 1))) {
        streak++;
        cursor = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }
}

