class MaintenanceAlert {
  final String vehicleId;
  final String plate;
  final String category; // 'Bakım', 'Muayene', 'Sigorta'
  final DateTime dueDate;
  final int daysRemaining;

  const MaintenanceAlert({
    required this.vehicleId,
    required this.plate,
    required this.category,
    required this.dueDate,
    required this.daysRemaining,
  });

  bool get isOverdue => daysRemaining < 0;
  bool get isDueToday => daysRemaining == 0;

  String get message {
    if (isOverdue) {
      return '$category tarihi ${daysRemaining.abs()} gün geçti.';
    }
    if (isDueToday) {
      return '$category tarihi bugün!';
    }
    return '$category tarihine $daysRemaining gün kaldı.';
  }
}

class VehicleMaintenance {
  final String vehicleId;
  final String? brandModel;
  final int? year;
  final int? currentKm;
  final DateTime? lastServiceDate;
  final DateTime? nextServiceDate;
  final int? nextServiceKm;
  final DateTime? inspectionDate;
  final DateTime? insuranceDate;
  final String? notes;

  const VehicleMaintenance({
    required this.vehicleId,
    this.brandModel,
    this.year,
    this.currentKm,
    this.lastServiceDate,
    this.nextServiceDate,
    this.nextServiceKm,
    this.inspectionDate,
    this.insuranceDate,
    this.notes,
  });

  static int _daysUntil(DateTime target, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(target.year, target.month, target.day);
    return due.difference(today).inDays;
  }

  /// Returns maintenance, inspection, and insurance alerts due within
  /// [warningDays] days (default: 7 days before due date) or overdue.
  List<MaintenanceAlert> getUpcomingAlerts({
    required String plate,
    int warningDays = 7,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final alerts = <MaintenanceAlert>[];

    void check(String category, DateTime? date) {
      if (date == null) return;
      final days = _daysUntil(date, ref);
      if (days <= warningDays) {
        alerts.add(
          MaintenanceAlert(
            vehicleId: vehicleId,
            plate: plate,
            category: category,
            dueDate: date,
            daysRemaining: days,
          ),
        );
      }
    }

    check('Bakım', nextServiceDate);
    check('Muayene', inspectionDate);
    check('Sigorta', insuranceDate);

    alerts.sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
    return alerts;
  }

  int? daysUntilNextService([DateTime? now]) {
    if (nextServiceDate == null) return null;
    return _daysUntil(nextServiceDate!, now ?? DateTime.now());
  }

  factory VehicleMaintenance.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }

    final rawBrand = json['brandModel']?.toString().trim();
    final rawNotes = json['notes']?.toString().trim();

    return VehicleMaintenance(
      vehicleId: (json['vehicleId'] ?? '').toString(),
      brandModel: (rawBrand == null || rawBrand.isEmpty) ? null : rawBrand,
      year: parseInt(json['year']),
      currentKm: parseInt(json['currentKm']),
      lastServiceDate: parseDate(json['lastServiceDate']),
      nextServiceDate: parseDate(json['nextServiceDate']),
      nextServiceKm: parseInt(json['nextServiceKm']),
      inspectionDate: parseDate(json['inspectionDate']),
      insuranceDate: parseDate(json['insuranceDate']),
      notes: (rawNotes == null || rawNotes.isEmpty) ? null : rawNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'vehicleId': vehicleId,
        'brandModel': brandModel,
        'year': year,
        'currentKm': currentKm,
        'lastServiceDate': lastServiceDate?.toIso8601String(),
        'nextServiceDate': nextServiceDate?.toIso8601String(),
        'nextServiceKm': nextServiceKm,
        'inspectionDate': inspectionDate?.toIso8601String(),
        'insuranceDate': insuranceDate?.toIso8601String(),
        'notes': notes,
      };
}

String formatDateTr(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d.$m.${date.year}';
}
