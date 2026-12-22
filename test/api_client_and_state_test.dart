import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parkzone/models/notification_item.dart';
import 'package:parkzone/services/api_client.dart';
import 'package:parkzone/services/storage_service.dart';
import 'package:parkzone/state/app_state.dart';

http.Response _jsonResponse(Map<String, dynamic> body, [int statusCode = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    statusCode,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('AppState & Backend API Integration', () {
    test('register stores JWT token, user, and initial vehicle', () async {
      late Map<String, dynamic> capturedBody;

      final mockHttp = MockClient((request) async {
        expect(request.url.path, '/api/auth/register');
        expect(request.method, 'POST');
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;

        return _jsonResponse({
          'message': 'Kayıt başarıyla tamamlandı.',
          'token': 'jwt_token_123',
          'user': {
            'id': '550e8400-e29b-41d4-a716-446655440000',
            'username': 'kerem_parkzone',
            'email': 'kerem@example.com',
            'firstName': 'Kerem',
            'lastName': 'Demirgun',
            'createdAt': '2026-11-27T18:50:00.000Z',
          },
          'vehicle': {
            'id': '7d444840-9dc0-11d1-b245-5ffdce74fad2',
            'plate': '34ABC123',
            'label': 'Gri Sedan',
            'createdAt': '2026-11-27T18:50:00.000Z',
          },
        }, 201);
      });

      final storage = MemoryStorage();
      final state = AppState.withClient(
        apiClient: ApiClient(client: mockHttp, baseUrl: 'http://localhost:3000'),
        storage: storage,
      );

      await state.register(
        username: 'kerem_parkzone',
        email: 'KEREM@example.com',
        password: 'Password123!',
        firstName: 'Kerem',
        lastName: 'Demirgun',
        plate: '34 abc 123',
        vehicleLabel: 'Gri Sedan',
      );

      expect(capturedBody['plate'], '34ABC123');
      expect(capturedBody['email'], 'kerem@example.com');
      expect(capturedBody['vehicleLabel'], 'Gri Sedan');
      expect(state.isAuthenticated, isTrue);
      expect(await storage.getToken(), 'jwt_token_123');
      expect(state.user?.fullName, 'Kerem Demirgun');
      expect(state.vehicles.single.plate, '34ABC123');
    });

    test('login fetches vehicles & notifications and attaches Bearer token',
        () async {
      final authHeaders = <String?>[];

      final mockHttp = MockClient((request) async {
        authHeaders.add(request.headers['Authorization']);
        if (request.url.path == '/api/auth/login') {
          return _jsonResponse({
            'message': 'Giriş başarılı.',
            'token': 'jwt_login_token',
            'user': {
              'id': 'u1',
              'username': 'kerem',
              'email': 'kerem@example.com',
              'firstName': 'Kerem',
              'lastName': 'Demirgun',
            },
          });
        }
        if (request.url.path == '/api/vehicles/my-vehicles') {
          return _jsonResponse({
            'vehicles': [
              {
                'id': 'v1',
                'plate': '06XYZ99',
                'label': 'Siyah Hatchback',
                'createdAt': '2026-11-27T18:55:00.000Z',
              },
            ],
          });
        }
        if (request.url.path == '/api/notifications/history') {
          return _jsonResponse({
            'notifications': [
              {
                'id': 'n1',
                'direction': 'received',
                'plate': '06XYZ99',
                'vehicleLabel': 'Siyah Hatchback',
                'type': 'BLOCKING',
                'message': 'Aracınız çıkışımı engelliyor.',
                'locationNote': 'A Blok',
                'status': 'SENT',
                'createdAt': '2026-11-27T19:00:00.000Z',
                'acknowledgedAt': null,
              },
            ],
            'sent': [],
            'received': [
              {
                'id': 'n1',
                'direction': 'received',
                'plate': '06XYZ99',
                'vehicleLabel': 'Siyah Hatchback',
                'type': 'BLOCKING',
                'message': 'Aracınız çıkışımı engelliyor.',
                'locationNote': 'A Blok',
                'status': 'SENT',
                'createdAt': '2026-11-27T19:00:00.000Z',
                'acknowledgedAt': null,
              },
            ],
          });
        }
        return _jsonResponse({'message': 'Not found'}, 404);
      });

      final state = AppState.withClient(
        apiClient: ApiClient(client: mockHttp, baseUrl: 'http://localhost:3000'),
        storage: MemoryStorage(),
      );

      await state.login(identifier: 'kerem', password: 'Password123!');

      expect(state.isAuthenticated, isTrue);
      expect(state.primaryPlate, '06XYZ99');
      expect(state.unreadNotificationsCount, 1);
      expect(authHeaders[0], isNull);
      expect(authHeaders[1], 'Bearer jwt_login_token');
      expect(authHeaders[2], 'Bearer jwt_login_token');
    });

    test('checkPlate, sendNotification, markStatus, and 429 cooldown handling',
        () async {
      var sendCalls = 0;

      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/vehicles/check/34ABC123') {
          return _jsonResponse({'plate': '34ABC123', 'registered': true});
        }
        if (request.url.path == '/api/notifications/send') {
          sendCalls++;
          if (sendCalls == 2) {
            return _jsonResponse({
              'message':
                  'Aynı araca kısa süre içinde tekrar bildirim gönderemezsiniz.',
            }, 429);
          }
          return _jsonResponse({
            'message': 'Anonim bildirim araç sahibine iletildi.',
            'notification': {
              'id': 'n_sent_1',
              'direction': 'sent',
              'plate': '34ABC123',
              'type': 'LIGHTS_ON',
              'message': 'Farlar açık kalmış olabilir.',
              'locationNote': 'Cadde',
              'status': 'SENT',
              'createdAt': '2026-11-27T19:00:00.000Z',
              'acknowledgedAt': null,
            },
          }, 201);
        }
        if (request.url.path == '/api/notifications/history') {
          return _jsonResponse({
            'notifications': [
              {
                'id': 'n_rec_1',
                'direction': 'received',
                'plate': '06XYZ99',
                'vehicleLabel': 'Siyah Hatchback',
                'type': 'BLOCKING',
                'message': 'Çıkışımı engelliyor.',
                'locationNote': null,
                'status': 'SENT',
                'createdAt': '2026-11-27T19:00:00.000Z',
                'acknowledgedAt': null,
              },
            ],
            'sent': [],
            'received': [
              {
                'id': 'n_rec_1',
                'direction': 'received',
                'plate': '06XYZ99',
                'vehicleLabel': 'Siyah Hatchback',
                'type': 'BLOCKING',
                'message': 'Çıkışımı engelliyor.',
                'locationNote': null,
                'status': 'SENT',
                'createdAt': '2026-11-27T19:00:00.000Z',
                'acknowledgedAt': null,
              },
            ],
          });
        }
        if (request.url.path == '/api/notifications/n_rec_1/status') {
          return _jsonResponse({
            'message': 'Bildirim durumu güncellendi.',
            'notification': {
              'id': 'n_rec_1',
              'direction': 'received',
              'plate': '06XYZ99',
              'vehicleLabel': 'Siyah Hatchback',
              'type': 'BLOCKING',
              'message': 'Çıkışımı engelliyor.',
              'locationNote': null,
              'status': 'ACKNOWLEDGED',
              'createdAt': '2026-11-27T19:00:00.000Z',
              'acknowledgedAt': '2026-11-27T19:02:00.000Z',
            },
          });
        }
        return _jsonResponse({}, 404);
      });

      final state = AppState.withClient(
        apiClient: ApiClient(
          client: mockHttp,
          baseUrl: 'http://localhost:3000',
          token: 'valid_token',
        ),
        storage: MemoryStorage(),
      );

      final check = await state.checkPlate('34 abc 123');
      expect(check.registered, isTrue);
      expect(check.plate, '34ABC123');

      final sent = await state.sendNotification(
        plate: '34 abc 123',
        type: NotificationType.lightsOn,
        locationNote: 'Cadde',
      );
      expect(sent.notification.type, NotificationType.lightsOn);

      await expectLater(
        state.sendNotification(plate: '34 abc 123'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isTooManyRequests, 'isTooManyRequests', isTrue),
        ),
      );

      expect(state.unreadNotificationsCount, 1);
      final acked = await state.markNotificationStatus(
        id: 'n_rec_1',
        status: NotificationStatus.acknowledged,
      );
      expect(acked.status, NotificationStatus.acknowledged);
      expect(state.unreadNotificationsCount, 0);
    });

    test('restoreSession clears token when /api/auth/me returns 401', () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.path, '/api/auth/me');
        return _jsonResponse(
          {'message': 'Oturum geçersiz veya süresi dolmuş.'},
          401,
        );
      });

      final storage = MemoryStorage();
      await storage.setToken('expired_token');
      final state = AppState.withClient(
        apiClient: ApiClient(client: mockHttp, baseUrl: 'http://localhost:3000'),
        storage: storage,
      );

      final ok = await state.restoreSession();
      expect(ok, isFalse);
      expect(await storage.getToken(), isNull);
      expect(state.isAuthenticated, isFalse);
    });
  });
}
