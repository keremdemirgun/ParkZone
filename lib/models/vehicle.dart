class VehicleModel {
  final String id;
  final String plate;
  final String? label;
  final DateTime? createdAt;

  const VehicleModel({
    required this.id,
    required this.plate,
    this.label,
    this.createdAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    final rawLabel = json['label']?.toString().trim();
    return VehicleModel(
      id: (json['id'] ?? '').toString(),
      plate: (json['plate'] ?? '').toString(),
      label: (rawLabel == null || rawLabel.isEmpty) ? null : rawLabel,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plate': plate,
        'label': label,
        'createdAt': createdAt?.toIso8601String(),
      };
}

class PlateCheckResult {
  final String plate;
  final bool registered;

  const PlateCheckResult({
    required this.plate,
    required this.registered,
  });

  factory PlateCheckResult.fromJson(Map<String, dynamic> json) {
    return PlateCheckResult(
      plate: (json['plate'] ?? '').toString(),
      registered: json['registered'] == true,
    );
  }
}
