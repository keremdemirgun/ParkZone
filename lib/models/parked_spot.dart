class ParkedSpot {
  final double latitude;
  final double longitude;
  final String address;
  final String? note;
  final String? plate;
  final DateTime savedAt;

  const ParkedSpot({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.note,
    this.plate,
    required this.savedAt,
  });

  factory ParkedSpot.fromJson(Map<String, dynamic> json) {
    return ParkedSpot(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: (json['address'] ?? '').toString(),
      note: json['note']?.toString(),
      plate: json['plate']?.toString(),
      savedAt: DateTime.tryParse(json['savedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'note': note,
        'plate': plate,
        'savedAt': savedAt.toIso8601String(),
      };
}
