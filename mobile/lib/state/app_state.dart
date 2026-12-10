import 'package:flutter/foundation.dart';

import '../models/notification_item.dart';
import '../models/parked_spot.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../services/api_client.dart';
import '../services/api_config.dart';
import '../services/auth_api.dart';
import '../services/notification_api.dart';
import '../services/storage_service.dart';
import '../services/vehicle_api.dart';

class AppState extends ChangeNotifier {
  final ApiClient apiClient;
  final AuthApi authApi;
  final VehicleApi vehicleApi;
  final NotificationApi notificationApi;
  final KeyValueStorage storage;

  UserModel? _user;
  List<VehicleModel> _vehicles = const [];
  NotificationHistory _history = const NotificationHistory.empty();
  ParkedSpot? _parkedSpot;
  bool _darkMode = false;
  String? _fcmToken;
  bool _initialized = false;

  factory AppState({
    ApiClient? apiClient,
    KeyValueStorage? storage,
  }) {
    return AppState._internal(
      apiClient: apiClient ?? ApiClient(),
      storage: storage ?? SharedPrefsStorage(),
    );
  }

  factory AppState.withClient({
    required ApiClient apiClient,
    required KeyValueStorage storage,
  }) {
    return AppState._internal(apiClient: apiClient, storage: storage);
  }

  AppState._internal({
    required this.apiClient,
    required this.storage,
  })  : authApi = AuthApi(apiClient),
        vehicleApi = VehicleApi(apiClient),
        notificationApi = NotificationApi(apiClient);

  UserModel? get user => _user;
  List<VehicleModel> get vehicles => List.unmodifiable(_vehicles);
  NotificationHistory get history => _history;
  ParkedSpot? get parkedSpot => _parkedSpot;
  bool get darkMode => _darkMode;
  String? get fcmToken => _fcmToken;
  bool get initialized => _initialized;
  bool get isAuthenticated => _user != null && (apiClient.token?.isNotEmpty ?? false);
  String get apiBaseUrl => apiClient.baseUrl;

  VehicleModel? get primaryVehicle =>
      _vehicles.isNotEmpty ? _vehicles.first : null;
  String? get primaryPlate => primaryVehicle?.plate;

  int get unreadNotificationsCount => _history.unreadReceivedCount;

  Future<void> loadPreferences() async {
    _darkMode = await storage.getDarkMode();
    final savedUrl = await storage.getApiBaseUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      apiClient.baseUrl = savedUrl;
    }
    _parkedSpot = await storage.getParkedSpot();
    _fcmToken = await storage.getFcmToken();
    _initialized = true;
    notifyListeners();
  }

  Future<bool> restoreSession() async {
    if (!_initialized) {
      await loadPreferences();
    }
    final savedToken = await storage.getToken();
    if (savedToken == null || savedToken.isEmpty) {
      return false;
    }

    apiClient.token = savedToken;
    try {
      final profile = await authApi.me();
      _user = profile.user;
      _vehicles = profile.vehicles;
      await refreshNotificationsSafe();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await logout();
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    final result = await authApi.login(
      identifier: identifier,
      password: password,
    );
    apiClient.token = result.token;
    await storage.setToken(result.token);
    _user = result.user;

    await Future.wait([
      refreshVehiclesSafe(),
      refreshNotificationsSafe(),
    ]);
    notifyListeners();
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? plate,
    String? vehicleLabel,
  }) async {
    final result = await authApi.register(
      username: username,
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      plate: plate,
      vehicleLabel: vehicleLabel,
    );
    apiClient.token = result.token;
    await storage.setToken(result.token);
    _user = result.user;
    _vehicles = result.vehicle != null ? [result.vehicle!] : const [];
    _history = const NotificationHistory.empty();
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final profile = await authApi.me();
    _user = profile.user;
    _vehicles = profile.vehicles;
    notifyListeners();
  }

  Future<void> refreshVehicles() async {
    _vehicles = await vehicleApi.getMyVehicles();
    notifyListeners();
  }

  Future<void> refreshVehiclesSafe() async {
    try {
      _vehicles = await vehicleApi.getMyVehicles();
    } catch (_) {}
  }

  Future<VehicleModel> addVehicle({
    required String plate,
    String? label,
  }) async {
    final vehicle = await vehicleApi.addVehicle(plate: plate, label: label);
    _vehicles = [vehicle, ..._vehicles];
    notifyListeners();
    return vehicle;
  }

  Future<String> deleteVehicle(String id) async {
    final message = await vehicleApi.deleteVehicle(id);
    _vehicles = _vehicles.where((v) => v.id != id).toList();
    notifyListeners();
    return message;
  }

  Future<PlateCheckResult> checkPlate(String plate) {
    return vehicleApi.checkPlate(plate);
  }

  Future<NotificationSendResult> sendNotification({
    required String plate,
    NotificationType type = NotificationType.blocking,
    String? message,
    String? locationNote,
  }) async {
    final result = await notificationApi.sendNotification(
      plate: plate,
      type: type,
      message: message,
      locationNote: locationNote,
    );
    await refreshNotificationsSafe();
    notifyListeners();
    return result;
  }

  Future<void> refreshNotifications() async {
    _history = await notificationApi.getHistory(direction: 'all');
    notifyListeners();
  }

  Future<void> refreshNotificationsSafe() async {
    try {
      _history = await notificationApi.getHistory(direction: 'all');
    } catch (_) {}
  }

  Future<NotificationItem> markNotificationStatus({
    required String id,
    required NotificationStatus status,
  }) async {
    final updated = await notificationApi.updateStatus(id: id, status: status);
    final updatedAll = _history.notifications
        .map((item) => item.id == id ? updated : item)
        .toList();
    final updatedReceived = _history.received
        .map((item) => item.id == id ? updated : item)
        .toList();
    _history = NotificationHistory(
      notifications: updatedAll,
      sent: _history.sent,
      received: updatedReceived,
    );
    notifyListeners();
    return updated;
  }

  Future<String> updateFcmToken(String token) async {
    final message = await authApi.updateFcmToken(token);
    _fcmToken = token.trim();
    await storage.setFcmToken(_fcmToken);
    notifyListeners();
    return message;
  }

  Future<HealthStatus> checkHealth() => authApi.checkHealth();

  Future<void> saveParkedSpot(ParkedSpot spot) async {
    _parkedSpot = spot;
    await storage.setParkedSpot(spot);
    notifyListeners();
  }

  Future<void> clearParkedSpot() async {
    _parkedSpot = null;
    await storage.setParkedSpot(null);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await storage.setDarkMode(value);
    notifyListeners();
  }

  Future<void> setApiBaseUrl(String? url) async {
    final normalized = (url == null || url.trim().isEmpty)
        ? ApiConfig.defaultBaseUrl
        : ApiConfig.normalizeBaseUrl(url);
    apiClient.baseUrl = normalized;
    await storage.setApiBaseUrl(
      url == null || url.trim().isEmpty ? null : normalized,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    apiClient.token = null;
    _user = null;
    _vehicles = const [];
    _history = const NotificationHistory.empty();
    await storage.setToken(null);
    notifyListeners();
  }
}
