class Medication {
  final String id;
  final String name;
  final String dosage;
  final String instructions;
  final String scheduledTime; // e.g. "9:00 PM"
  final bool isDueNow;
  final bool isTakenToday;
  final int totalStock;
  final int stockRemaining;
  final int lowStockThreshold;
  final String frequency; // e.g. "2 times/day"
  final int durationDays;
  final DateTime prescribedDate;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.instructions,
    required this.scheduledTime,
    this.isDueNow = false,
    this.isTakenToday = false,
    required this.totalStock,
    required this.stockRemaining,
    this.lowStockThreshold = 5,
    this.frequency = "2 times/day",
    this.durationDays = 5,
    required this.prescribedDate,
  });

  bool get isLowStock => stockRemaining <= lowStockThreshold;
  bool get isAlmostFinished => stockRemaining <= 2;

  double get stockPercentage =>
      totalStock > 0 ? (stockRemaining / totalStock).clamp(0.0, 1.0) : 0.0;

  String get stockStatusLabel {
    if (isAlmostFinished) return 'Almost Finished';
    if (isLowStock) return 'Low Stock';
    return 'Sufficient';
  }

  Medication copyWith({
    String? id,
    String? name,
    String? dosage,
    String? instructions,
    String? scheduledTime,
    bool? isDueNow,
    bool? isTakenToday,
    int? totalStock,
    int? stockRemaining,
    int? lowStockThreshold,
    String? frequency,
    int? durationDays,
    DateTime? prescribedDate,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      instructions: instructions ?? this.instructions,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      isDueNow: isDueNow ?? this.isDueNow,
      isTakenToday: isTakenToday ?? this.isTakenToday,
      totalStock: totalStock ?? this.totalStock,
      stockRemaining: stockRemaining ?? this.stockRemaining,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      frequency: frequency ?? this.frequency,
      durationDays: durationDays ?? this.durationDays,
      prescribedDate: prescribedDate ?? this.prescribedDate,
    );
  }
}
