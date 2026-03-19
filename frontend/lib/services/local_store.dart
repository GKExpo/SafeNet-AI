import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_result.dart';

class LocalStore {
  static const _onboardingKey = 'safenet_onboarding_complete';
  static const _historyKey = 'safenet_scan_history';

  Future<bool> getOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, value);
  }

  Future<List<ScanResult>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    return ScanResult.decodeList(raw);
  }

  Future<void> saveHistory(List<ScanResult> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, ScanResult.encodeList(history));
  }
}
