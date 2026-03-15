// lib/features/credit_health/ui/widgets/score_history_chart.dart
// Requires: fl_chart: ^0.68.0

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../data/credit_health_models.dart';

class ScoreHistoryChart extends StatelessWidget {
  final List<CreditHistoryEntry> history;
  const ScoreHistoryChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    // history is newest-first from API; reverse for chart
    final sorted = [...history].reversed.toList();
    final spots  = <FlSpot>[];

    for (int i = 0; i < sorted.length; i++) {
      final score = sorted[i].score;
      if (score != null) spots.add(FlSpot(i.toDouble(), score.toDouble()));
    }

    if (spots.isEmpty) return const SizedBox.shrink();

    final scores  = spots.map((s) => s.y).toList();
    final minY    = (scores.reduce((a, b) => a < b ? a : b) - 30).clamp(300, 850);
    final maxY    = (scores.reduce((a, b) => a > b ? a : b) + 30).clamp(300, 850);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SCORE HISTORY',
            style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600,
              letterSpacing: 0.5, color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                minY: minY.toDouble(),
                maxY: maxY.toDouble(),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 20,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= sorted.length) return const SizedBox.shrink();
                        final d = sorted[i].pullDate;
                        return Text(
                          _monthLabel(d),
                          style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: const Color(0xFF0D7F8C),
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, i) {
                        // Highlight event markers
                        final entry = sorted[i];
                        final hasEvent = entry.flags.collectionActive || entry.flags.chargeoffActive;
                        return FlDotCirclePainter(
                          radius:      hasEvent ? 5 : 3.5,
                          color:       hasEvent ? const Color(0xFFB91C1C) : const Color(0xFF0D7F8C),
                          strokeWidth: 0,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF0D7F8C).withOpacity(0.08),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1B3A6B),
                    getTooltipItems: (spots) => spots.map((s) {
                      return LineTooltipItem(
                        '${s.y.toInt()}',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _monthLabel(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[d.month - 1];
  }
}


// ─── What Changed Card ────────────────────────────────────────────
// lib/features/credit_health/ui/widgets/what_changed_card.dart

import '../../data/credit_health_models.dart';

class WhatChangedCard extends StatelessWidget {
  final CreditSnapshot snapshot;
  const WhatChangedCard({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final items = _buildItems();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WHAT CHANGED THIS MONTH',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Text(
              'Your profile looks stable this month — keep it up!',
              style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
            )
          else
            ...items.map((item) => _ChangeItem(item: item)),
        ],
      ),
    );
  }

  List<_Item> _buildItems() {
    final items = <_Item>[];
    final delta = snapshot.scoreDelta;

    if (delta != null && delta.abs() >= 5) {
      final positive = delta > 0;
      items.add(_Item(
        color: positive ? const Color(0xFF1E7D4F) : const Color(0xFFB91C1C),
        title: positive ? 'Score improved ${delta} points' : 'Score dropped ${delta.abs()} points',
        subtitle: positive ? 'On-time payment history improved' : 'Check for new derogatory activity',
      ));
    }

    if (snapshot.hasRecentCollection) {
      items.add(const _Item(
        color: Color(0xFFB91C1C),
        title: 'New collection account detected',
        subtitle: 'This can significantly impact your score',
      ));
    }

    if (snapshot.hasRecentChargeoff) {
      items.add(const _Item(
        color: Color(0xFFB91C1C),
        title: 'New charge-off detected',
        subtitle: 'Review your accounts below',
      ));
    }

    if (snapshot.loanActivity.inquiryLast30d) {
      items.add(const _Item(
        color: Color(0xFFB45309),
        title: 'Online loan inquiry detected',
        subtitle: 'Recent application in the last 30 days',
      ));
    }

    if (snapshot.loanActivity.tempRecord) {
      items.add(const _Item(
        color: Color(0xFFB45309),
        title: 'Pending loan approval elsewhere',
        subtitle: 'A loan was approved but not yet funded',
      ));
    }

    return items;
  }
}

class _Item {
  final Color color;
  final String title;
  final String subtitle;
  const _Item({required this.color, required this.title, required this.subtitle});
}

class _ChangeItem extends StatelessWidget {
  final _Item item;
  const _ChangeItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8, height: 8, margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(item.subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ─── Alert Banner ─────────────────────────────────────────────────
// lib/features/credit_health/ui/widgets/alert_banner.dart

class AlertBanner extends StatelessWidget {
  final CreditAlert alert;
  final VoidCallback onTap;
  const AlertBanner({super.key, required this.alert, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (alert.alertLevel) {
      AlertLevel.critical => (const Color(0xFFFEE2E2), const Color(0xFFB91C1C), 'CRITICAL'),
      AlertLevel.warning  => (const Color(0xFFFEF3C7), const Color(0xFFB45309), 'WARNING'),
      AlertLevel.info     => (const Color(0xFFE0F4F6), const Color(0xFF0D7F8C), 'INFO'),
    };

    return GestureDetector(
      onTap: !alert.isRead ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: bg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
              child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg, letterSpacing: 0.3)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.message, style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A), height: 1.4)),
                  const SizedBox(height: 4),
                  Text(_formatDate(alert.createdAt), style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
            if (!alert.isRead)
              Container(
                width: 8, height: 8, margin: const EdgeInsets.only(top: 4, left: 4),
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}


// ─── Score Factor Chips ───────────────────────────────────────────
// lib/features/credit_health/ui/widgets/score_factor_chips.dart

const _reasonCodeLabels = <int, String>{
  97: 'Too few credit accounts',
  95: 'Too many unpaid collection accounts',
  15: 'Most recent delinquency too recent',
  8:  'Not enough on-time installment payments',
  10: 'Proportion of balances to limits too high',
  38: 'Serious delinquency',
  12: 'Too many accounts with balances',
};

class ScoreFactorChips extends StatelessWidget {
  final List<int> reasonCodes;
  const ScoreFactorChips({super.key, required this.reasonCodes});

  @override
  Widget build(BuildContext context) {
    final displayCodes = reasonCodes.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SCORE FACTORS',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 12),
          Row(
            children: displayCodes.map((code) {
              final label = _reasonCodeLabels[code] ?? 'Credit factor $code';
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Factor ${displayCodes.indexOf(code) + 1}',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), letterSpacing: 0.3)),
                      const SizedBox(height: 4),
                      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF0F172A), height: 1.3)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}


// ─── MLA Banner ───────────────────────────────────────────────────
// lib/features/credit_health/ui/widgets/mla_banner.dart

class MlaBanner extends StatelessWidget {
  const MlaBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0D7F8C).withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_rounded, color: Color(0xFF0D7F8C), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'As an active duty service member, special protections apply to your account under the Military Lending Act.',
              style: TextStyle(fontSize: 12, color: Color(0xFF0D4F6B), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}


// ─── No-hit Banner ────────────────────────────────────────────────
// lib/features/credit_health/ui/widgets/no_hit_banner.dart

class NoHitBanner extends StatelessWidget {
  const NoHitBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFF94A3B8), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your profile shows limited alt-credit data — this is normal for many customers. Your VantageScore still applies.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
