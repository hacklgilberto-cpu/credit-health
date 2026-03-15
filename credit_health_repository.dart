// lib/features/credit_health/data/credit_health_repository.dart

import 'package:dio/dio.dart';
import 'credit_health_models.dart';

class CreditHealthRepository {
  final Dio _dio;

  CreditHealthRepository({required Dio dio}) : _dio = dio;

  // ─── Current snapshot ──────────────────────────────────────────
  Future<CreditSnapshot> fetchSnapshot(String customerId) async {
    final response = await _dio.get('/api/v1/credit-health/$customerId');
    return CreditSnapshot.fromJson(response.data as Map<String, dynamic>);
  }

  // ─── History ───────────────────────────────────────────────────
  Future<List<CreditHistoryEntry>> fetchHistory(
    String customerId, {
    int months = 12,
  }) async {
    final response = await _dio.get(
      '/api/v1/credit-health/$customerId/history',
      queryParameters: {'months': months},
    );
    final list = (response.data['history'] as List<dynamic>);
    return list
        .map((e) => CreditHistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Alerts ────────────────────────────────────────────────────
  Future<List<CreditAlert>> fetchAlerts(
    String customerId, {
    bool unreadOnly = false,
  }) async {
    final response = await _dio.get(
      '/api/v1/credit-health/$customerId/alerts',
      queryParameters: {'unread': unreadOnly},
    );
    final list = (response.data['alerts'] as List<dynamic>);
    return list
        .map((e) => CreditAlert.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Mark alert read ───────────────────────────────────────────
  Future<void> markAlertRead(String alertId) async {
    await _dio.patch('/api/v1/credit-health/alerts/$alertId/read');
  }
}
