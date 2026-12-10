import '../core/utils/validators.dart';
import '../models/notification_item.dart';
import 'api_client.dart';

class NotificationSendResult {
  final String message;
  final NotificationItem notification;

  const NotificationSendResult({
    required this.message,
    required this.notification,
  });
}

class NotificationApi {
  final ApiClient _client;

  const NotificationApi(this._client);

  Future<NotificationSendResult> sendNotification({
    required String plate,
    NotificationType type = NotificationType.blocking,
    String? message,
    String? locationNote,
  }) async {
    final cleanMessage = message?.trim() ?? '';
    final cleanLocation = locationNote?.trim() ?? '';

    final json = await _client.post(
      '/api/notifications/send',
      body: {
        'plate': PzValidators.normalizePlate(plate),
        'type': type.apiValue,
        if (cleanMessage.isNotEmpty) 'message': cleanMessage,
        if (cleanLocation.isNotEmpty) 'locationNote': cleanLocation,
      },
    );

    return NotificationSendResult(
      message: (json['message'] ?? 'Anonim bildirim iletildi.').toString(),
      notification: NotificationItem.fromJson(
        (json['notification'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  Future<NotificationHistory> getHistory({String direction = 'all'}) async {
    final json = await _client.get(
      '/api/notifications/history',
      queryParameters: {'direction': direction},
    );
    return NotificationHistory.fromJson(json);
  }

  Future<NotificationItem> updateStatus({
    required String id,
    required NotificationStatus status,
  }) async {
    final json = await _client.patch(
      '/api/notifications/${Uri.encodeComponent(id)}/status',
      body: {'status': status.apiValue},
    );
    return NotificationItem.fromJson(
      (json['notification'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
