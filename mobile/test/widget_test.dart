import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parkzone/main.dart';
import 'package:parkzone/screens/auth/welcome_auth_screen.dart';
import 'package:parkzone/screens/home/home_screen.dart';
import 'package:parkzone/screens/notifications/notifications_screen.dart';
import 'package:parkzone/screens/notifications/reach_driver_screen.dart';
import 'package:parkzone/screens/vehicles/vehicles_screen.dart';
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

AppState _createTestState(MockClient client, {String? token}) {
  return AppState.withClient(
    apiClient: ApiClient(
      client: client,
      baseUrl: 'http://localhost:3000',
      token: token,
    ),
    storage: MemoryStorage(),
  );
}

void main() {
  testWidgets('WelcomeAuthScreen navigates to LoginScreen and shows error on 401',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return _jsonResponse(
          {'message': 'Kullanıcı adı veya şifre hatalı.'},
          401,
        );
      }
      return _jsonResponse({}, 404);
    });

    final state = _createTestState(mockHttp);
    await tester.pumpWidget(
      ParkZoneApp(state: state, home: const WelcomeAuthScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hoşgeldin'), findsOneWidget);
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Kayıt ol'), findsOneWidget);

    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();

    expect(find.text('Tekrar hoşgeldin'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'kerem');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');

    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();

    expect(find.text('Kullanıcı adı veya şifre hatalı.'), findsOneWidget);
  });

  testWidgets('HomeScreen displays all 4 feature cards in ParkZone design',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockHttp = MockClient((_) async => _jsonResponse({}));
    final state = _createTestState(mockHttp, token: 'tok');

    await tester.pumpWidget(
      ParkZoneApp(
        state: state,
        home: const HomeScreen(
          enableLocationServices: false,
          enableMapTiles: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Konumun hazır'), findsOneWidget);
    expect(find.text('Park yerim'), findsOneWidget);
    expect(find.text('Sürücüye ulaş'), findsOneWidget);
    expect(find.text('Görüşmelerim'), findsOneWidget);
    expect(find.text('Aracım'), findsOneWidget);
  });

  testWidgets('ReachDriverScreen checks plate and sends anonymous notification',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/vehicles/check/34ABC123') {
        return _jsonResponse({'plate': '34ABC123', 'registered': true});
      }
      if (request.url.path == '/api/notifications/send') {
        return _jsonResponse({
          'message': 'Anonim bildirim araç sahibine iletildi.',
          'notification': {
            'id': 'n1',
            'direction': 'sent',
            'plate': '34ABC123',
            'type': 'BLOCKING',
            'message': 'Aracınız çıkışımı engelliyor.',
            'locationNote': 'A Blok',
            'status': 'SENT',
            'createdAt': '2026-11-27T19:00:00.000Z',
            'acknowledgedAt': null,
          },
        }, 201);
      }
      if (request.url.path == '/api/notifications/history') {
        return _jsonResponse({'notifications': [], 'sent': [], 'received': []});
      }
      return _jsonResponse({}, 404);
    });

    final state = _createTestState(mockHttp, token: 'tok');
    await tester.pumpWidget(
      ParkZoneApp(state: state, home: const ReachDriverScreen()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '34 abc 123');
    await tester.tap(find.text('Plaka Kayıtlı mı Kontrol Et'));
    await tester.pumpAndSettle();

    expect(find.textContaining('34 ABC 123 ParkZone sisteminde kayıtlı'),
        findsOneWidget);

    await tester.ensureVisible(find.text('Anonim Bildirim Gönder'));
    await tester.tap(find.text('Anonim Bildirim Gönder'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Anonim bildirim araç sahibine iletildi.'),
      findsOneWidget,
    );
  });

  testWidgets('VehiclesScreen and NotificationsScreen render backend data',
      (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/vehicles/my-vehicles') {
        return _jsonResponse({
          'vehicles': [
            {
              'id': 'v1',
              'plate': '34ABC123',
              'label': 'Gri Sedan',
              'createdAt': '2026-11-27T18:50:00.000Z',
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
              'plate': '34ABC123',
              'vehicleLabel': 'Gri Sedan',
              'type': 'LIGHTS_ON',
              'message': 'Farlar açık kalmış olabilir.',
              'locationNote': 'B1 Otopark',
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
              'plate': '34ABC123',
              'vehicleLabel': 'Gri Sedan',
              'type': 'LIGHTS_ON',
              'message': 'Farlar açık kalmış olabilir.',
              'locationNote': 'B1 Otopark',
              'status': 'SENT',
              'createdAt': '2026-11-27T19:00:00.000Z',
              'acknowledgedAt': null,
            },
          ],
        });
      }
      return _jsonResponse({}, 404);
    });

    final state = _createTestState(mockHttp, token: 'tok');

    await tester.pumpWidget(
      ParkZoneApp(state: state, home: const VehiclesScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('34 ABC 123'), findsOneWidget);
    expect(find.text('Gri Sedan'), findsOneWidget);

    await tester.pumpWidget(
      ParkZoneApp(state: state, home: const NotificationsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Farlar açık kalmış olabilir.'), findsOneWidget);
    expect(find.text('Onayla / Geliyorum'), findsOneWidget);
  });
}
