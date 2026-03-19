import 'package:flutter/material.dart';

import '../models/dashboard_summary.dart';
import '../models/scan_result.dart';
import 'local_store.dart';

class AppState extends ChangeNotifier {
  AppState({required this.localStore});

  final LocalStore localStore;

  bool onboardingComplete = false;
  bool ready = false;
  List<ScanResult> _history = <ScanResult>[];

  List<ScanResult> get history => List.unmodifiable(_history);

  DashboardSummary get dashboard => DashboardSummary.fromHistory(_history);

  Future<void> initialize() async {
    onboardingComplete = await localStore.getOnboardingComplete();
    _history = await localStore.getHistory();
    ready = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingComplete = true;
    await localStore.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> addScanResult(ScanResult result) async {
    _history = [result, ..._history.where((item) => item.id != result.id)];
    await localStore.saveHistory(_history);
    notifyListeners();
  }

  Future<void> mergeHistory(List<ScanResult> items) async {
    final merged = <String, ScanResult>{};
    for (final item in [...items, ..._history]) {
      merged[item.id] = item;
    }
    _history = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await localStore.saveHistory(_history);
    notifyListeners();
  }

  Future<void> recordFeedback(String id, String verdict) async {
    _history = _history
        .map((item) => item.id == id ? item.copyWith(feedback: verdict) : item)
        .toList();
    await localStore.saveHistory(_history);
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope is missing in the tree.');
    return scope!.notifier!;
  }
}

