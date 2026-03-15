// lib/features/credit_health/data/credit_health_models.dart

// ─── Main snapshot ────────────────────────────────────────────────
class CreditSnapshot {
  final DateTime pullDate;
  final int? score;
  final int? scoreDelta;
  final String? scoreBand;
  final bool isNoHit;
  final int activeDuty;
  final List<int> reasonCodes;
  final CollectionSummary collections;
  final ChargeoffSummary chargeoffs;
  final LoanActivity loanActivity;
  final VelocitySummary velocity;

  const CreditSnapshot({
    required this.pullDate,
    this.score,
    this.scoreDelta,
    this.scoreBand,
    required this.isNoHit,
    required this.activeDuty,
    required this.reasonCodes,
    required this.collections,
    required this.chargeoffs,
    required this.loanActivity,
    required this.velocity,
  });

  factory CreditSnapshot.fromJson(Map<String, dynamic> j) => CreditSnapshot(
        pullDate:    DateTime.parse(j['pullDate'] as String),
        score:       j['score'] as int?,
        scoreDelta:  j['scoreDelta'] as int?,
        scoreBand:   j['scoreBand'] as String?,
        isNoHit:     j['isNoHit'] as bool? ?? false,
        activeDuty:  j['activeDuty'] as int? ?? 9,
        reasonCodes: (j['reasonCodes'] as List<dynamic>?)?.cast<int>() ?? [],
        collections: CollectionSummary.fromJson(j['collections'] as Map<String, dynamic>? ?? {}),
        chargeoffs:  ChargeoffSummary.fromJson(j['chargeoffs']   as Map<String, dynamic>? ?? {}),
        loanActivity:LoanActivity.fromJson(j['loanActivity']     as Map<String, dynamic>? ?? {}),
        velocity:    VelocitySummary.fromJson(j['velocity']      as Map<String, dynamic>? ?? {}),
      );

  // Score band colour for UI
  String get bandColorHex {
    if (score == null) return '#94A3B8';
    if (score! < 580)  return '#B91C1C';
    if (score! < 670)  return '#B45309';
    if (score! < 740)  return '#0D7F8C';
    if (score! < 800)  return '#1E7D4F';
    return '#0D4F6B';
  }

  bool get isActiveDuty       => activeDuty == 1;
  bool get isMlaDataError     => activeDuty == 7 || activeDuty == 9;
  bool get hasRecentCollection => collections.dateOfLast != null;
  bool get hasRecentChargeoff  => chargeoffs.dateOfLast  != null;
}

class CollectionSummary {
  final int count;
  final double? amount;
  final DateTime? dateOfLast;

  const CollectionSummary({required this.count, this.amount, this.dateOfLast});

  factory CollectionSummary.fromJson(Map<String, dynamic> j) => CollectionSummary(
        count:     j['count']     as int?    ?? 0,
        amount:    (j['amount']   as num?)?.toDouble(),
        dateOfLast:j['dateOfLast'] != null ? DateTime.tryParse(j['dateOfLast'] as String) : null,
      );
}

class ChargeoffSummary {
  final int count;
  final double? amount;
  final DateTime? dateOfLast;

  const ChargeoffSummary({required this.count, this.amount, this.dateOfLast});

  factory ChargeoffSummary.fromJson(Map<String, dynamic> j) => ChargeoffSummary(
        count:     j['count']     as int?    ?? 0,
        amount:    (j['amount']   as num?)?.toDouble(),
        dateOfLast:j['dateOfLast'] != null ? DateTime.tryParse(j['dateOfLast'] as String) : null,
      );
}

class LoanActivity {
  final bool inquiryLast30d;
  final int? daysOpenLast90d;
  final bool tempRecord;

  const LoanActivity({
    required this.inquiryLast30d,
    this.daysOpenLast90d,
    required this.tempRecord,
  });

  factory LoanActivity.fromJson(Map<String, dynamic> j) => LoanActivity(
        inquiryLast30d: j['inquiryLast30d'] as bool? ?? false,
        daysOpenLast90d:j['daysOpenLast90d'] as int?,
        tempRecord:     j['tempRecord']     as bool? ?? false,
      );
}

class VelocitySummary {
  final int inquiries24h;
  final int inquiries7d;
  final int clusters24h;

  const VelocitySummary({
    required this.inquiries24h,
    required this.inquiries7d,
    required this.clusters24h,
  });

  factory VelocitySummary.fromJson(Map<String, dynamic> j) => VelocitySummary(
        inquiries24h: j['inquiries24h'] as int? ?? 0,
        inquiries7d:  j['inquiries7d']  as int? ?? 0,
        clusters24h:  j['clusters24h']  as int? ?? 0,
      );
}

// ─── History entry ────────────────────────────────────────────────
class CreditHistoryEntry {
  final DateTime pullDate;
  final int? score;
  final int? scoreDelta;
  final String? scoreBand;
  final bool isNoHit;
  final HistoryFlags flags;

  const CreditHistoryEntry({
    required this.pullDate,
    this.score,
    this.scoreDelta,
    this.scoreBand,
    required this.isNoHit,
    required this.flags,
  });

  factory CreditHistoryEntry.fromJson(Map<String, dynamic> j) => CreditHistoryEntry(
        pullDate:  DateTime.parse(j['pullDate'] as String),
        score:     j['score']     as int?,
        scoreDelta:j['scoreDelta'] as int?,
        scoreBand: j['scoreBand'] as String?,
        isNoHit:   j['isNoHit']  as bool? ?? false,
        flags:     HistoryFlags.fromJson(j['flags'] as Map<String, dynamic>? ?? {}),
      );
}

class HistoryFlags {
  final bool collectionActive;
  final bool chargeoffActive;
  final bool tempRecord;
  final bool loanInquiry;

  const HistoryFlags({
    required this.collectionActive,
    required this.chargeoffActive,
    required this.tempRecord,
    required this.loanInquiry,
  });

  factory HistoryFlags.fromJson(Map<String, dynamic> j) => HistoryFlags(
        collectionActive: j['collectionActive'] as bool? ?? false,
        chargeoffActive:  j['chargeoffActive']  as bool? ?? false,
        tempRecord:       j['tempRecord']        as bool? ?? false,
        loanInquiry:      j['loanInquiry']       as bool? ?? false,
      );
}

// ─── Alert ────────────────────────────────────────────────────────
enum AlertLevel { info, warning, critical }

class CreditAlert {
  final String id;
  final String alertType;
  final AlertLevel alertLevel;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const CreditAlert({
    required this.id,
    required this.alertType,
    required this.alertLevel,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory CreditAlert.fromJson(Map<String, dynamic> j) => CreditAlert(
        id:         j['id']         as String,
        alertType:  j['alert_type'] as String,
        alertLevel: _parseLevel(j['alert_level'] as String),
        message:    j['message_customer'] as String,
        isRead:     j['is_read_customer'] as bool? ?? false,
        createdAt:  DateTime.parse(j['created_at'] as String),
      );

  static AlertLevel _parseLevel(String s) {
    switch (s) {
      case 'critical': return AlertLevel.critical;
      case 'warning':  return AlertLevel.warning;
      default:         return AlertLevel.info;
    }
  }
}
