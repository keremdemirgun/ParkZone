enum NotificationType {
  blocking(
    'BLOCKING',
    'Çıkışı Engelliyor',
    'Aracınız çıkışımı engelliyor, lütfen müsait olduğunuzda hareket ettirir misiniz?',
  ),
  wrongPark(
    'WRONG_PARK',
    'Hatalı Park',
    'Aracınız hatalı park edilmiş görünüyor, kontrol edebilir misiniz?',
  ),
  lightsOn(
    'LIGHTS_ON',
    'Farlar Açık',
    'Aracınızın farları açık kalmış olabilir, bilginize.',
  ),
  emergency(
    'EMERGENCY',
    'Acil Durum',
    'Acil durum: Aracınızın bulunduğu alandan acilen çekilmesi gerekiyor.',
  ),
  other(
    'OTHER',
    'Diğer',
    'Aracınız hakkında bir bilgilendirme mesajınız var.',
  );

  final String apiValue;
  final String titleTr;
  final String defaultMessage;

  const NotificationType(this.apiValue, this.titleTr, this.defaultMessage);

  static NotificationType fromApi(String? value) {
    final upper = (value ?? '').trim().toUpperCase();
    return NotificationType.values.firstWhere(
      (t) => t.apiValue == upper,
      orElse: () => NotificationType.other,
    );
  }
}

enum NotificationStatus {
  sent('SENT', 'İletildi'),
  read('READ', 'Okundu'),
  acknowledged('ACKNOWLEDGED', 'Onaylandı');

  final String apiValue;
  final String labelTr;

  const NotificationStatus(this.apiValue, this.labelTr);

  static NotificationStatus fromApi(String? value) {
    final upper = (value ?? '').trim().toUpperCase();
    return NotificationStatus.values.firstWhere(
      (s) => s.apiValue == upper,
      orElse: () => NotificationStatus.sent,
    );
  }
}

enum NotificationDirection {
  sent('sent'),
  received('received');

  final String apiValue;
  const NotificationDirection(this.apiValue);

  static NotificationDirection fromApi(String? value) {
    return (value ?? '').toLowerCase() == 'received'
        ? NotificationDirection.received
        : NotificationDirection.sent;
  }
}

class NotificationItem {
  final String id;
  final NotificationDirection direction;
  final String plate;
  final String? vehicleLabel;
  final NotificationType type;
  final String message;
  final String? locationNote;
  final NotificationStatus status;
  final DateTime createdAt;
  final DateTime? acknowledgedAt;

  const NotificationItem({
    required this.id,
    required this.direction,
    required this.plate,
    this.vehicleLabel,
    required this.type,
    required this.message,
    this.locationNote,
    required this.status,
    required this.createdAt,
    this.acknowledgedAt,
  });

  bool get isReceived => direction == NotificationDirection.received;
  bool get isUnread => isReceived && status == NotificationStatus.sent;

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final rawLabel = json['vehicleLabel']?.toString().trim();
    final rawLocation = json['locationNote']?.toString().trim();
    return NotificationItem(
      id: (json['id'] ?? '').toString(),
      direction: NotificationDirection.fromApi(json['direction']?.toString()),
      plate: (json['plate'] ?? '').toString(),
      vehicleLabel: (rawLabel == null || rawLabel.isEmpty) ? null : rawLabel,
      type: NotificationType.fromApi(json['type']?.toString()),
      message: (json['message'] ?? '').toString(),
      locationNote:
          (rawLocation == null || rawLocation.isEmpty) ? null : rawLocation,
      status: NotificationStatus.fromApi(json['status']?.toString()),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      acknowledgedAt: json['acknowledgedAt'] != null
          ? DateTime.tryParse(json['acknowledgedAt'].toString())
          : null,
    );
  }
}

class NotificationHistory {
  final List<NotificationItem> notifications;
  final List<NotificationItem> sent;
  final List<NotificationItem> received;

  const NotificationHistory({
    required this.notifications,
    required this.sent,
    required this.received,
  });

  const NotificationHistory.empty()
      : notifications = const [],
        sent = const [],
        received = const [];

  int get unreadReceivedCount =>
      received.where((n) => n.status == NotificationStatus.sent).length;

  factory NotificationHistory.fromJson(Map<String, dynamic> json) {
    List<NotificationItem> parseList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(NotificationItem.fromJson)
          .toList();
    }

    return NotificationHistory(
      notifications: parseList(json['notifications']),
      sent: parseList(json['sent']),
      received: parseList(json['received']),
    );
  }
}
