// lib/features/credit_health/ui/widgets/score_hero_card.dart

import 'package:flutter/material.dart';
import '../../data/credit_health_models.dart';

class ScoreHeroCard extends StatelessWidget {
  final CreditSnapshot snapshot;

  const ScoreHeroCard({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final score = snapshot.score;
    final delta = snapshot.scoreDelta;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B3A6B), Color(0xFF0D4F6B)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VANTAGESCORE 3.0',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              color: Color(0x99FFFFFF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                score != null ? '$score' : '—',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                  letterSpacing: -2,
                ),
              ),
              if (score != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    snapshot.scoreBand ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xBBFFFFFF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (delta != null)
            _DeltaBadge(delta: delta)
          else
            const Text(
              'First snapshot — check back next month for trends',
              style: TextStyle(fontSize: 12, color: Color(0x88FFFFFF)),
            ),
          if (score != null) ...[
            const SizedBox(height: 16),
            _ScoreBar(score: score),
          ],
        ],
      ),
    );
  }
}

class _DeltaBadge extends StatelessWidget {
  final int delta;
  const _DeltaBadge({required this.delta});

  @override
  Widget build(BuildContext context) {
    final isPositive = delta >= 0;
    final label      = isPositive ? '+$delta this month' : '$delta this month';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 14,
            color: isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFCA5A5),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFCA5A5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final int score;
  const _ScoreBar({required this.score});

  @override
  Widget build(BuildContext context) {
    final pct = (score - 300) / (850 - 300);

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Track
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            // Gradient fill
            FractionallySizedBox(
              widthFactor: pct.clamp(0.0, 1.0),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFF22C55E)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            _Tick('300'), _Tick('580'), _Tick('670'),
            _Tick('740'), _Tick('800'), _Tick('850'),
          ],
        ),
      ],
    );
  }
}

class _Tick extends StatelessWidget {
  final String label;
  const _Tick(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(fontSize: 10, color: Color(0x55FFFFFF)),
    );
  }
}
