import 'package:equatable/equatable.dart';

import '../../core/utils/json_utils.dart';

enum FlockPhase {
  brooding,
  growing,
  laying,
  completed,
}

class Flock extends Equatable {
  final String id;
  final String flockId;
  final String farmId;
  final String flockNo;
  final String batchName;
  final String shedNo;
  final String breed;
  final DateTime hatchDate;
  final DateTime purchaseDate;
  final int ageAtPurchaseDays;
  final int chicksReceived;
  final int currentBirds;
  final double? averageChickWeightGm;
  final int pulletsHoused;
  final FlockPhase phase;
  final String status;
  final List<bool> disinfectionChecklist;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Flock({
    required this.id,
    String? flockId,
    required this.farmId,
    required this.flockNo,
    String? batchName,
    this.shedNo = '',
    this.breed = 'BV 300',
    required this.hatchDate,
    DateTime? purchaseDate,
    this.ageAtPurchaseDays = 1,
    required this.chicksReceived,
    int? currentBirds,
    this.averageChickWeightGm,
    this.pulletsHoused = 0,
    this.phase = FlockPhase.brooding,
    this.status = 'RUNNING',
    this.disinfectionChecklist = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  })  : flockId = flockId ?? id,
        batchName = batchName ?? flockNo,
        currentBirds = currentBirds ?? chicksReceived,
        purchaseDate = purchaseDate ?? hatchDate;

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
    String? flockId,
    String? farmId,
    String? flockNo,
    String? batchName,
    String? shedNo,
    String? breed,
    DateTime? hatchDate,
    DateTime? purchaseDate,
    int? ageAtPurchaseDays,
    int? chicksReceived,
    int? currentBirds,
    double? averageChickWeightGm,
    int? pulletsHoused,
    FlockPhase? phase,
    String? status,
    List<bool>? disinfectionChecklist,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Flock(
      id: id ?? this.id,
      flockId: flockId ?? this.flockId,
      farmId: farmId ?? this.farmId,
      flockNo: flockNo ?? this.flockNo,
      batchName: batchName ?? this.batchName,
      shedNo: shedNo ?? this.shedNo,
      breed: breed ?? this.breed,
      hatchDate: hatchDate ?? this.hatchDate,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      ageAtPurchaseDays: ageAtPurchaseDays ?? this.ageAtPurchaseDays,
      chicksReceived: chicksReceived ?? this.chicksReceived,
      currentBirds: currentBirds ?? this.currentBirds,
      averageChickWeightGm: averageChickWeightGm ?? this.averageChickWeightGm,
      pulletsHoused: pulletsHoused ?? this.pulletsHoused,
      phase: phase ?? this.phase,
      status: status ?? this.status,
      disinfectionChecklist: disinfectionChecklist ?? this.disinfectionChecklist,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Body sent to the backend. The live bird count is never sent: the server keeps it
  /// from the daily logs, so an old copy on the phone cannot overwrite it.
  Map<String, dynamic> toJson() => {
        'flockId': flockId,
        'farmId': farmId,
        'batchName': flockNo,
        'shedNo': shedNo,
        'breed': breed,
        'hatchDate': ymd(hatchDate),
        'placementDate': ymd(purchaseDate),
        'ageAtPlacementDays': ageAtPurchaseDays,
        'initialBirds': chicksReceived,
        'averageChickWeightGm': averageChickWeightGm,
        'pulletsHoused': pulletsHoused,
        'phase': phase.name,
        'status': status,
        'disinfectionChecklist': disinfectionChecklist,
        'notes': notes,
      };

  /// Reads the backend format, and the old on-phone backup format. [id] is the flock's business code.
  factory Flock.fromJson(Map<String, dynamic> json) {
    final code = asString(pick(json, ['flockId', 'id', '_id'])) ?? '';
    final age = asInt(pick(json, ['ageAtPlacementDays', 'ageAtPurchaseDays'])) ?? 1;
    final placed = parseDate(pick(json, ['placementDate', 'purchaseDate']));
    final hatch = parseDate(json['hatchDate']) ??
        placed?.subtract(Duration(days: (age < 1 ? 1 : age) - 1)) ??
        DateTime.now();
    final chicks = asInt(pick(json, ['initialBirds', 'chicksReceived'])) ?? 0;
    final name = asString(pick(json, ['batchName', 'flockNo'])) ?? '';
    return Flock(
      id: code,
      flockId: code,
      farmId: asString(json['farmId']) ?? '',
      flockNo: name,
      batchName: name,
      shedNo: asString(json['shedNo']) ?? '',
      breed: asString(json['breed']) ?? 'BV 300',
      hatchDate: hatch,
      purchaseDate: placed ?? hatch,
      ageAtPurchaseDays: age < 1 ? 1 : age,
      chicksReceived: chicks,
      currentBirds: asInt(json['currentBirds']) ?? chicks,
      averageChickWeightGm: asDouble(json['averageChickWeightGm']),
      pulletsHoused: asInt(json['pulletsHoused']) ?? 0,
      phase: FlockPhase.values.firstWhere(
        (e) => e.name == json['phase'],
        orElse: () => FlockPhase.brooding,
      ),
      status: asString(json['status']) ?? 'RUNNING',
      disinfectionChecklist: (json['disinfectionChecklist'] as List<dynamic>?)
              ?.map((e) => e == true)
              .toList() ??
          const [],
      notes: asString(json['notes']),
      createdAt: parseDate(pick(json, ['createdDate', 'createdAt'])) ?? DateTime.now(),
      updatedAt: parseDate(pick(json, ['updatedDate', 'updatedAt'])) ??
          parseDate(pick(json, ['createdDate', 'createdAt'])) ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        flockId,
        farmId,
        flockNo,
        batchName,
        shedNo,
        breed,
        hatchDate,
        purchaseDate,
        ageAtPurchaseDays,
        chicksReceived,
        currentBirds,
        averageChickWeightGm,
        pulletsHoused,
        phase,
        status,
        disinfectionChecklist,
        notes,
        createdAt,
        updatedAt,
      ];
}
