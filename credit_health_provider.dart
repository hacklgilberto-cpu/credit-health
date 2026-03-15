// lib/features/credit_health/logic/credit_health_provider.dart
// Uses Riverpod (flutter_riverpod + riverpod_annotation).
// Add to pubspec.yaml:
//   flutter_riverpod: ^2.5.1
//   riverpod_annotation: ^2.3.5
//   dio: ^5.4.3
//   fl_chart: ^0.68.0

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/credit_health_models.dart';
import '../data/credit_health_repository.dart';
import '../../core/dio_provider.dart'; // your app-level Dio provider

// ─── Repository provider ──────────────────────────────────────────
final creditHealthRepositoryProvider = Provider<CreditHealthRepository>((ref) {
  return CreditHealthRepository(dio: ref.watch(dioProvider));
});

// ─── Snapshot provider ────────────────────────────────────────────
final creditSnapshotProvider = FutureProvider.family<CreditSnapshot, String>(
  (ref, customerId) async {
    final repo = ref.watch(creditHealthRepositoryProvider);
    return repo.fetchSnapshot(customerId);
  },
);

// ─── History provider ─────────────────────────────────────────────
final creditHistoryProvider =
    FutureProvider.family<List<CreditHistoryEntry>, String>(
  (ref, customerId) async {
    final repo = ref.watch(creditHealthRepositoryProvider);
    return repo.fetchHistory(customerId, months: 12);
  },
);

// ─── Alerts provider ──────────────────────────────────────────────
final creditAlertsProvider =
    FutureProvider.family<List<CreditAlert>, String>(
  (ref, customerId) async {
    final repo = ref.watch(creditHealthRepositoryProvider);
    return repo.fetchAlerts(customerId);
  },
);

// ─── Unread alert count ───────────────────────────────────────────
final unreadAlertCountProvider = Provider.family<AsyncValue<int>, String>(
  (ref, customerId) {
    return ref.watch(creditAlertsProvider(customerId)).whenData(
          (alerts) => alerts.where((a) => !a.isRead).length,
        );
  },
);

// ─── Mark alert read (mutation) ───────────────────────────────────
// Call via: ref.read(markAlertReadProvider(customerId).notifier).mark(alertId)
class MarkAlertReadNotifier extends AutoDisposeNotifier<void> {
  @override
  void build() {}

  Future<void> mark(String customerId, String alertId) async {
    final repo = ref.read(creditHealthRepositoryProvider);
    await repo.markAlertRead(alertId);
    // Invalidate so the alerts list refreshes
    ref.invalidate(creditAlertsProvider(customerId));
    ref.invalidate(unreadAlertCountProvider(customerId));
  }
}

final markAlertReadProvider =
    NotifierProvider.autoDispose<MarkAlertReadNotifier, void>(
  MarkAlertReadNotifier.new,
);
