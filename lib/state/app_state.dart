import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../models/notification_item.dart';
import '../models/parked_spot.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../models/vehicle_avatar.dart';
import '../models/vehicle_maintenance.dart';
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
  StreamSubscription<String>? _tokenDinleyici;
  bool _initialized = false;
  bool _isDemoMode = false;

  // Rahatsız Etme Modu (varsayılan: 01:00 - 08:00)
  bool _dndEnabled = false;
  int _dndStartMinutes = 60;
  int _dndEndMinutes = 480;

  // Avatar & Profil Resmi
  VehicleBodyType _avatarBodyType = VehicleBodyType.sedan;
  String? _profileImagePath;

  // Araç Bakım Kayıtları (vehicleId -> VehicleMaintenance)
  Map<String, VehicleMaintenance> _maintenanceMap = {};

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
  bool get isDemoMode => _isDemoMode;
  bool get isAuthenticated =>
      _user != null && (apiClient.token?.isNotEmpty ?? false);
  String get apiBaseUrl => apiClient.baseUrl;

  bool get dndEnabled => _dndEnabled;
  int get dndStartMinutes => _dndStartMinutes;
  int get dndEndMinutes => _dndEndMinutes;

  VehicleBodyType get avatarBodyType => _avatarBodyType;
  String? get profileImagePath => _profileImagePath;

  VehicleModel? get primaryVehicle =>
      _vehicles.isNotEmpty ? _vehicles.first : null;
  String? get primaryPlate => primaryVehicle?.plate;

  int get unreadNotificationsCount => _history.unreadReceivedCount;

  /// Returns true when Do Not Disturb mode is currently active.
  bool isDndActiveNow([DateTime? now]) {
    if (!_dndEnabled) return false;
    final ref = now ?? DateTime.now();
    final current = ref.hour * 60 + ref.minute;
    if (_dndStartMinutes == _dndEndMinutes) return true;
    if (_dndStartMinutes < _dndEndMinutes) {
      return current >= _dndStartMinutes && current < _dndEndMinutes;
    }
    // Overnight range (e.g. 23:00 - 07:00)
    return current >= _dndStartMinutes || current < _dndEndMinutes;
  }

  String formatDndTime(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  VehicleMaintenance? getMaintenance(String vehicleId) =>
      _maintenanceMap[vehicleId];

  /// Returns all maintenance/inspection/insurance alerts due within 7 days.
  List<MaintenanceAlert> get upcomingMaintenanceAlerts {
    final alerts = <MaintenanceAlert>[];
    for (final v in _vehicles) {
      final m = _maintenanceMap[v.id];
      if (m != null) {
        alerts.addAll(m.getUpcomingAlerts(plate: v.plate, warningDays: 7));
      }
    }
    alerts.sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
    return alerts;
  }

  Future<void> loadPreferences() async {
    _darkMode = await storage.getDarkMode();
    final savedUrl = await storage.getApiBaseUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      apiClient.baseUrl = savedUrl;
    }
    _parkedSpot = await storage.getParkedSpot();
    _fcmToken = await storage.getFcmToken();
    _dndEnabled = await storage.getDndEnabled();
    _dndStartMinutes = await storage.getDndStartMinutes();
    _dndEndMinutes = await storage.getDndEndMinutes();
    _avatarBodyType =
        VehicleBodyTypeX.fromId(await storage.getAvatarBodyType());
    _profileImagePath = await storage.getProfileImagePath();
    _maintenanceMap = await storage.getMaintenanceMap();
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
      unawaited(_fcmEsitle());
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
    unawaited(_fcmEsitle());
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
    unawaited(_fcmEsitle());
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final profile = await authApi.me();
    _user = profile.user;
    _vehicles = profile.vehicles;
    notifyListeners();
  }

  Future<void> refreshVehicles() async {
    if (_isDemoMode) {
      notifyListeners();
      return;
    }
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
    if (_isDemoMode) {
      final clean = plate.trim().replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
      final demo = VehicleModel(
        id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
        plate: clean,
        label: label?.trim(),
        createdAt: DateTime.now(),
      );
      _vehicles = [demo, ..._vehicles];
      notifyListeners();
      return demo;
    }
    final vehicle = await vehicleApi.addVehicle(plate: plate, label: label);
    _vehicles = [vehicle, ..._vehicles];
    notifyListeners();
    return vehicle;
  }

  Future<String> deleteVehicle(String id) async {
    if (_isDemoMode) {
      _vehicles = _vehicles.where((v) => v.id != id).toList();
      if (_maintenanceMap.remove(id) != null) {
        await storage.setMaintenanceMap(_maintenanceMap);
      }
      notifyListeners();
      return 'Araç silindi (demo).';
    }
    final message = await vehicleApi.deleteVehicle(id);
    _vehicles = _vehicles.where((v) => v.id != id).toList();
    if (_maintenanceMap.remove(id) != null) {
      await storage.setMaintenanceMap(_maintenanceMap);
    }
    notifyListeners();
    return message;
  }

  Future<void> saveMaintenance(VehicleMaintenance record) async {
    _maintenanceMap = {
      ..._maintenanceMap,
      record.vehicleId: record,
    };
    await storage.setMaintenanceMap(_maintenanceMap);
    notifyListeners();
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
    if (_isDemoMode) {
      notifyListeners();
      return;
    }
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

  /// Cihazın FCM token'ını alıp sunucuya gönderir.
  Future<void> _fcmEsitle() async {
    if (kIsWeb) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await updateFcmToken(token);

      // Token değişirse sunucuya yenisini gönder.
      _tokenDinleyici ??=
          FirebaseMessaging.instance.onTokenRefresh.listen((yeni) async {
            if (!isAuthenticated || _isDemoMode) return;
            try {
              await updateFcmToken(yeni);
            } catch (e) {
              debugPrint('Token güncellenemedi: $e');
            }
          });
    } catch (e) {
      debugPrint('Token gönderilemedi: $e');
    }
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

  Future<void> setDndEnabled(bool value) async {
    _dndEnabled = value;
    await storage.setDndEnabled(value);
    notifyListeners();
  }

  Future<void> setDndSchedule({
    required int startMinutes,
    required int endMinutes,
  }) async {
    _dndStartMinutes = startMinutes;
    _dndEndMinutes = endMinutes;
    await storage.setDndStartMinutes(startMinutes);
    await storage.setDndEndMinutes(endMinutes);
    notifyListeners();
  }

  Future<void> setAvatarBodyType(VehicleBodyType type) async {
    _avatarBodyType = type;
    await storage.setAvatarBodyType(type.id);
    notifyListeners();
  }

  Future<void> setProfileImagePath(String? path) async {
    _profileImagePath = path;
    await storage.setProfileImagePath(path);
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

  Future<void> enterDemoMode() async {
    _isDemoMode = true;
    apiClient.token = 'demo_local_token';
    _user = const UserModel(
      id: 'demo-user-1',
      username: 'demo_surucu',
      email: 'demo@parkzone.app',
      firstName: 'Demo',
      lastName: 'Sürücü',
    );
    _vehicles = [
      VehicleModel(
        id: 'demo-veh-1',
        plate: '34ABC123',
        label: 'Gri Hatchback (Demo)',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
    ];
    if (!_maintenanceMap.containsKey('demo-veh-1')) {
      final now = DateTime.now();
      _maintenanceMap = {
        ..._maintenanceMap,
        'demo-veh-1': VehicleMaintenance(
          vehicleId: 'demo-veh-1',
          brandModel: 'Volkswagen Golf',
          year: 2021,
          currentKm: 64200,
          lastServiceDate: DateTime(now.year - 1, now.month, now.day),
          nextServiceDate: now.add(const Duration(days: 5)),
          nextServiceKm: 75000,
          inspectionDate: now.add(const Duration(days: 90)),
          insuranceDate: now.add(const Duration(days: 140)),
          notes: 'Yağ ve filtre değişimi',
        ),
      };
      await storage.setMaintenanceMap(_maintenanceMap);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _isDemoMode = false;
    // Çıkış yapılan hesabın bildirimleri bu telefona gelmesin.
    if (!kIsWeb) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {}
    }
    _fcmToken = null;
    await storage.setFcmToken(null);
    apiClient.token = null;
    _user = null;
    _vehicles = const [];
    _history = const NotificationHistory.empty();
    await storage.setToken(null);
    notifyListeners();
  }
}
