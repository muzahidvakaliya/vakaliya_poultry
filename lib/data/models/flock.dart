import 'package:equatable/equatable.dart';

enum FlockPhase {
  brooding,
  growing,
  laying,
  completed,
}

class Flock extends Equatable {
  final String id;
  final String farmId;
  final String flockNo;
  final String shedNo;
  final String breed;
  /// True hatch date (computed from arrival − age at purchase when needed).
  final DateTime hatchDate;
  /// When birds arrived at this farm.
  final DateTime purchaseDate;
  /// Age in days on purchase/arrival day (1 = fresh day-old chicks).
  final int ageAtPurchaseDays;
  final int chicksReceived;
  final double? averageChickWeightGm;
  final int pulletsHoused;
  final FlockPhase phase;
  final List<bool> disinfectionChecklist;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Flock({
    required this.id,
    required this.farmId,
    required this.flockNo,
    required this.shedNo,
    this.breed = 'BV 300',
    required this.hatchDate,
    DateTime? purchaseDate,
    this.ageAtPurchaseDays = 1,
    required this.chicksReceived,
    this.averageChickWeightGm,
    this.pulletsHoused = 0,
    this.phase = FlockPhase.brooding,
    this.disinfectionChecklist = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  }) : purchaseDate = purchaseDate ?? hatchDate;

  /// Derive hatch date when farmer buys older birds.
  static DateTime hatchFromArrival({
    required DateTime arrivalDate,
    required int ageAtPurchaseDays,
  }) {
    final age = ageAtPurchaseDays < 1 ? 1 : ageAtPurchaseDays;
    return DateTime(arrivalDate.year, arrivalDate.month, arrivalDate.day)
        .subtract(Duration(days: age - 1));
  }

  static FlockPhase phaseForAgeDays(int ageDays) {
    if (ageDays <= 28) return FlockPhase.brooding;
    if (ageDays < 126) return FlockPhase.growing;
    return FlockPhase.laying;
  }

  int ageInDays([DateTime? onDate]) {
    final d = onDate ?? DateTime.now();
    return d
            .difference(
                DateTime(hatchDate.year, hatchDate.month, hatchDate.day))
            .inDays +
        1;
  }

  int ageInWeeks([DateTime? onDate]) {
    final days = ageInDays(onDate);
    return ((days - 1) / 7).floor() + 1;
  }

  Flock copyWith({
    String? id,
    String? farmId,
    String? flockNo,
    String? shedNo,
    String? breed,
    DateTime? hatchDate,
    DateTime? purchaseDate,
    int? ageAtPurchaseDays,
    int? chicksReceived,
    double? averageChickWeightGm,
    int? pulletsHoused,
    FlockPhase? phase,
    List<bool>? disinfectionChecklist,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Flock(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      flockNo: flockNo ?? this.flockNo,
      shedNo: shedNo ?? this.shedNo,
      breed: breed ?? this.breed,
      hatchDate: hatchDate ?? this.hatchDate,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      ageAtPurchaseDays: ageAtPurchaseDays ?? this.ageAtPurchaseDays,
      chicksReceived: chicksReceived ?? this.chicksReceived,
      averageChickWeightGm: averageChickWeightGm ?? this.averageChickWeightGm,
      pulletsHoused: pulletsHoused ?? this.pulletsHoused,
      phase: phase ?? this.phase,
      disinfectionChecklist: disinfectionChecklist ?? this.disinfectionChecklist,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'farmId': farmId,
        'flockNo': flockNo,
        'shedNo': shedNo,
        'breed': breed,
        'hatchDate': hatchDate.toIso8601String(),
        'purchaseDate': purchaseDate.toIso8601String(),
        'ageAtPurchaseDays': ageAtPurchaseDays,
        'chicksReceived': chicksReceived,
        'averageChickWeightGm': averageChickWeightGm,
        'pulletsHoused': pulletsHoused,
        'phase': phase.name,
        'disinfectionChecklist': disinfectionChecklist,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Flock.fromJson(Map<String, dynamic> json) {
    final hatch = DateTime.parse(json['hatchDate'] as String);
    return Flock(
      id: json['id'] as String,
      farmId: json['farmId'] as String,
      flockNo: json['flockNo'] as String,
      shedNo: json['shedNo'] as String? ?? '',
      breed: json['breed'] as String? ?? 'BV 300',
      hatchDate: hatch,
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'] as String)
          : hatch,
      ageAtPurchaseDays: json['ageAtPurchaseDays'] as int? ?? 1,
      chicksReceived: json['chicksReceived'] as int,
      averageChickWeightGm:
          (json['averageChickWeightGm'] as num?)?.toDouble(),
      pulletsHoused: json['pulletsHoused'] as int? ?? 0,
      phase: FlockPhase.values.firstWhere(
        (e) => e.name == json['phase'],
        orElse: () => FlockPhase.brooding,
      ),
      disinfectionChecklist:
          (json['disinfectionChecklist'] as List<dynamic>?)
                  ?.map((e) => e as bool)
                  .toList() ??
              const [],
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        farmId,
        flockNo,
        shedNo,
        breed,
        hatchDate,
        purchaseDate,
        ageAtPurchaseDays,
        chicksReceived,
        averageChickWeightGm,
        pulletsHoused,
        phase,
        disinfectionChecklist,
        notes,
        createdAt,
        updatedAt,
      ];
}
