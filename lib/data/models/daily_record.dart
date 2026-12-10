import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

class DailyRecord extends Equatable {
  final String id;
  final String logId;
  final String flockId;
  final DateTime date;
  final int ageInDays;
  final double feedKg;
  final double waterConsumedL;
  final int eggsCollected;
  final int mortality;
  final int culls;
  final double? bodyWeightGm;
  final double? temperatureC;
  final String? remark;
  final String? recordedBy;

  /// How [feedKg] was decided: 'entered', 'standard' (BV 300 table), 'previous' (same g/bird as last entry),
  /// or null for records saved before this existed (treated as entered).
  final String? feedSource;

  const DailyRecord({
    required this.id,
    String? logId,
    required this.flockId,
    required this.date,
    this.ageInDays = 1,
    this.feedKg = 0,
    this.waterConsumedL = 0,
    this.eggsCollected = 0,
    this.mortality = 0,
    this.culls = 0,
    this.bodyWeightGm,
    this.temperatureC,
    this.remark,
    this.recordedBy,
    this.feedSource,
  }) : logId = logId ?? id;

  int get depletion => mortality + culls;

  DailyRecord copyWith({
    String? id,
    String? logId,
    String? flockId,
    DateTime? date,
    int? ageInDays,
    double? feedKg,
    double? waterConsumedL,
    int? eggsCollected,
    int? mortality,
    int? culls,
    double? bodyWeightGm,
    double? temperatureC,
    String? remark,
    String? recordedBy,
    String? feedSource,
  }) {
    return DailyRecord(
      id: id ?? this.id,
      logId: logId ?? this.logId,
      flockId: flockId ?? this.flockId,
      date: date ?? this.date,
      ageInDays: ageInDays ?? this.ageInDays,
      feedKg: feedKg ?? this.feedKg,
      waterConsumedL: waterConsumedL ?? this.waterConsumedL,
      eggsCollected: eggsCollected ?? this.eggsCollected,
      mortality: mortality ?? this.mortality,
      culls: culls ?? this.culls,
      bodyWeightGm: bodyWeightGm ?? this.bodyWeightGm,
      temperatureC: temperatureC ?? this.temperatureC,
      remark: remark ?? this.remark,
      recordedBy: recordedBy ?? this.recordedBy,
      feedSource: feedSource ?? this.feedSource,
    );
  }

  /// Body sent to the backend. The server saves one log per flock per day and works out the
  /// bird count and feed/egg stock from it.
  Map<String, dynamic> toJson() => {
        'logId': logId,
        'flockId': flockId,
        'logDate': ymd(date),
        'mortalityCount': mortality,
        'culls': culls,
        'eggsCollected': eggsCollected,
        'feedConsumedKg': feedKg,
        'waterConsumedL': waterConsumedL,
        if (bodyWeightGm != null) 'avgWeightGrams': bodyWeightGm,
        if (temperatureC != null) 'temperatureC': temperatureC,
        'notes': remark,
        'feedSource': feedSource,
      };

  /// Reads the backend format, and the old on-phone backup format. [id] is the log's business id.
  factory DailyRecord.fromJson(Map<String, dynamic> json) {
    final code = asString(pick(json, ['logId', 'id', '_id'])) ?? '';
    final weight = asDouble(pick(json, ['avgWeightGrams', 'bodyWeightGm']));
    final temp = asDouble(json['temperatureC']);
    return DailyRecord(
      id: code,
      logId: code,
      flockId: asString(json['flockId']) ?? '',
      date: parseDate(pick(json, ['logDate', 'date'])) ?? DateTime.now(),
      ageInDays: asInt(json['ageInDays']) ?? 1,
      feedKg: asDouble(pick(json, ['feedConsumedKg', 'feedKg'])) ?? 0,
      waterConsumedL: asDouble(json['waterConsumedL']) ?? 0,
      eggsCollected: asInt(json['eggsCollected']) ?? 0,
      mortality: asInt(pick(json, ['mortalityCount', 'mortality'])) ?? 0,
      culls: asInt(json['culls']) ?? 0,
      // The server stores 0 for "not measured".
      bodyWeightGm: weight == null || weight == 0 ? null : weight,
      temperatureC: temp == null || temp == 0 ? null : temp,
      remark: asString(pick(json, ['notes', 'remark'])),
      recordedBy: asString(json['recordedBy']),
      feedSource: asString(json['feedSource']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        logId,
        flockId,
        date,
        ageInDays,
        feedKg,
        waterConsumedL,
        eggsCollected,
        mortality,
        culls,
        bodyWeightGm,
        temperatureC,
        remark,
        recordedBy,
        feedSource,
      ];
}
