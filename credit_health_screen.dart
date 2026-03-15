// lib/features/credit_health/ui/credit_health_screen.dart
// Drop into your profile page:
//   child: CreditHealthScreen(customerId: currentUser.id)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/credit_health_provider.dart';
import '../data/credit_health_models.dart';
import 'widgets/score_hero_card.dart';
import 'widgets/score_history_chart.dart';
import 'widgets/what_changed_card.dart';
import 'widgets/alert_banner.dart';
import 'widgets/score_factor_chips.dart';
import 'widgets/mla_banner.dart';
import 'widgets/no_hit_banner.dart';

class CreditHealthScreen extends ConsumerWidget {
  final String customerId;

  const CreditHealthScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(creditSnapshotProvider(customerId));
    final historyAsync  = ref.watch(creditHistoryProvider(customerId));
    final alertsAsync   = ref.watch(creditAlertsProvider(customerId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Credit Health',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: Color(0xFF0F172A),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF94A3B8)),
            onPressed: () {
              ref.invalidate(creditSnapshotProvider(customerId));
              ref.invalidate(creditHistoryProvider(customerId));
              ref.invalidate(creditAlertsProvider(customerId));
            },
          ),
        ],
      ),
      body: snapshotAsync.when(
        loading: () => const _LoadingSkeleton(),
        error:   (e, _) => _ErrorState(onRetry: () => ref.invalidate(creditSnapshotProvider(customerId))),
        data:    (snapshot) => RefreshIndicator(
          color: const Color(0xFF0D7F8C),
          onRefresh: () async {
            ref.invalidate(creditSnapshotProvider(customerId));
            ref.invalidate(creditHistoryProvider(customerId));
            ref.invalidate(creditAlertsProvider(customerId));
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              // ── MLA banner (compliance — always first if triggered) ──
              if (snapshot.isActiveDuty) const MlaBanner(),
              if (snapshot.isActiveDuty) const SizedBox(height: 12),

              // ── No-hit state ─────────────────────────────────────
              if (snapshot.isNoHit) const NoHitBanner(),
              if (snapshot.isNoHit) const SizedBox(height: 12),

              // ── Score hero ────────────────────────────────────────
              ScoreHeroCard(snapshot: snapshot),
              const SizedBox(height: 12),

              // ── History chart ─────────────────────────────────────
              historyAsync.when(
                loading: () => const _ChartSkeleton(),
                error:   (_, __) => const SizedBox.shrink(),
                data:    (history) => ScoreHistoryChart(history: history),
              ),
              const SizedBox(height: 12),

              // ── What changed ──────────────────────────────────────
              WhatChangedCard(snapshot: snapshot),
              const SizedBox(height: 12),

              // ── Score factors ─────────────────────────────────────
              if (!snapshot.isNoHit && snapshot.reasonCodes.isNotEmpty)
                ScoreFactorChips(reasonCodes: snapshot.reasonCodes),
              if (!snapshot.isNoHit && snapshot.reasonCodes.isNotEmpty)
                const SizedBox(height: 12),

              // ── Alerts ────────────────────────────────────────────
              alertsAsync.when(
                loading: () => const SizedBox.shrink(),
                error:   (_, __) => const SizedBox.shrink(),
                data:    (alerts) => alerts.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        children: alerts
                            .take(5)
                            .map((a) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: AlertBanner(
                                    alert: a,
                                    onTap: () => ref
                                        .read(markAlertReadProvider.notifier)
                                        .mark(customerId, a.id),
                                  ),
                                ))
                            .toList(),
                      ),
              ),
              const SizedBox(height: 24),
              const _DataDisclosure(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Loading skeleton ─────────────────────────────────────────────
class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _shimmer(height: 160, radius: 16),
        const SizedBox(height: 12),
        _shimmer(height: 140, radius: 12),
        const SizedBox(height: 12),
        _shimmer(height: 100, radius: 12),
      ],
    );
  }

  Widget _shimmer({required double height, double radius = 8}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

// ─── Error state ──────────────────────────────────────────────────
class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: Color(0xFF94A3B8)),
            const SizedBox(height: 16),
            const Text(
              'We could not load your credit data.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Color(0xFF475569), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0D7F8C),
                side: const BorderSide(color: Color(0xFF0D7F8C)),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data disclosure footer ───────────────────────────────────────
class _DataDisclosure extends StatelessWidget {
  const _DataDisclosure();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Credit score provided by VantageScore 3.0 via Experian. '
      'This is a soft inquiry and does not affect your credit score. '
      'Updated monthly.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11, color: Color(0xFFCBD5E1), height: 1.5),
    );
  }
}
