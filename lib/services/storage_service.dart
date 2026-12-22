import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/parked_spot.dart';
import '../models/vehicle_maintenance.dart';

abstract class KeyValueStorage {
  Future<String?> getToken();
  Future<void> setToken(String? token);

  Future<bool> getDarkMode();
  Future<void> setDarkMode(bool value);

  Future<String?> getApiBaseUrl();
  Future<void> setApiBaseUrl(String? url);

  Future<ParkedSpot?> getParkedSpot();
  Future<void> setParkedSpot(ParkedSpot? spot);

  Future<String?> getFcmToken();
  Future<void> setFcmToken(String? fcmToken);

  Future<bool> getDndEnabled();
  Future<void> setDndEnabled(bool value);

  Future<int> getDndStartMinutes();
  Future<void> setDndStartMinutes(int minutes);

  Future<int> getDndEndMinutes();
  Future<void> setDndEndMinutes(int minutes);

  Future<String?> getAvatarBodyType();
  Future<void> setAvatarBodyType(String? typeId);

  Future<String?> getProfileImagePath();
  Future<void> setProfileImagePath(String? path);

  Future<Map<String, VehicleMaintenance>> getMaintenanceMap();
  Future<void> setMaintenanceMap(Map<String, VehicleMaintenance> map);
}

class SharedPrefsStorage implements KeyValueStorage {
  static const _kToken = 'pz_jwt_token';
  static const _kDarkMode = 'pz_dark_mode';
  static const _kApiBaseUrl = 'pz_api_base_url';
  static const _kParkedSpot = 'pz_parked_spot';
  static const _kFcmToken = 'pz_fcm_token';
  static const _kDndEnabled = 'pz_dnd_enabled';
  static const _kDndStart = 'pz_dnd_start_minutes';
  static const _kDndEnd = 'pz_dnd_end_minutes';
  static const _kAvatarType = 'pz_avatar_body_type';
  static const _kProfileImage = 'pz_profile_image_path';
  static const _kMaintenance = 'pz_vehicle_maintenance';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<String?> getToken() async => (await _instance()).getString(_kToken);

  @override
  Future<void> setToken(String? token) async {
    final prefs = await _instance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_kToken);
    } else {
      await prefs.setString(_kToken, token);
    }
  }

  @override
  Future<bool> getDarkMode() async =>
      (await _instance()).getBool(_kDarkMode) ?? false;

  @override
  Future<void> setDarkMode(bool value) async {
    await (await _instance()).setBool(_kDarkMode, value);
  }

  @override
  Future<String?> getApiBaseUrl() async =>
      (await _instance()).getString(_kApiBaseUrl);

  @override
  Future<void> setApiBaseUrl(String? url) async {
    final prefs = await _instance();
    if (url == null || url.trim().isEmpty) {
      await prefs.remove(_kApiBaseUrl);
    } else {
      await prefs.setString(_kApiBaseUrl, url.trim());
    }
  }

  @override
  Future<ParkedSpot?> getParkedSpot() async {
    final raw = (await _instance()).getString(_kParkedSpot);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        return ParkedSpot.fromJson(map);
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> setParkedSpot(ParkedSpot? spot) async {
    final prefs = await _instance();
    if (spot == null) {
      await prefs.remove(_kParkedSpot);
    } else {
      await prefs.setString(_kParkedSpot, jsonEncode(spot.toJson()));
    }
  }

  @override
  Future<String?> getFcmToken() async =>
      (await _instance()).getString(_kFcmToken);

  @override
  Future<void> setFcmToken(String? fcmToken) async {
    final prefs = await _instance();
    if (fcmToken == null || fcmToken.trim().isEmpty) {
      await prefs.remove(_kFcmToken);
    } else {
      await prefs.setString(_kFcmToken, fcmToken.trim());
    }
  }

  @override
  Future<bool> getDndEnabled() async =>
      (await _instance()).getBool(_kDndEnabled) ?? false;

  @override
  Future<void> setDndEnabled(bool value) async {
    await (await _instance()).setBool(_kDndEnabled, value);
  }

  @override
  Future<int> getDndStartMinutes() async =>
      (await _instance()).getInt(_kDndStart) ?? 60; // 01:00

  @override
  Future<void> setDndStartMinutes(int minutes) async {
    await (await _instance()).setInt(_kDndStart, minutes);
  }

  @override
  Future<int> getDndEndMinutes() async =>
      (await _instance()).getInt(_kDndEnd) ?? 480; // 08:00

  @override
  Future<void> setDndEndMinutes(int minutes) async {
    await (await _instance()).setInt(_kDndEnd, minutes);
  }

  @override
  Future<String?> getAvatarBodyType() async =>
      (await _instance()).getString(_kAvatarType);

  @override
  Future<void> setAvatarBodyType(String? typeId) async {
    final prefs = await _instance();
    if (typeId == null || typeId.isEmpty) {
      await prefs.remove(_kAvatarType);
    } else {
      await prefs.setString(_kAvatarType, typeId);
    }
  }

  @override
  Future<String?> getProfileImagePath() async =>
      (await _instance()).getString(_kProfileImage);

  @override
  Future<void> setProfileImagePath(String? path) async {
    final prefs = await _instance();
    if (path == null || path.isEmpty) {
      await prefs.remove(_kProfileImage);
    } else {
      await prefs.setString(_kProfileImage, path);
    }
  }

  @override
  Future<Map<String, VehicleMaintenance>> getMaintenanceMap() async {
    final raw = (await _instance()).getString(_kMaintenance);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final result = <String, VehicleMaintenance>{};
        decoded.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            result[key] = VehicleMaintenance.fromJson(value);
          }
        });
        return result;
      }
    } catch (_) {}
    return {};
  }

  @override
  Future<void> setMaintenanceMap(Map<String, VehicleMaintenance> map) async {
    final prefs = await _instance();
    final encoded = <String, dynamic>{};
    map.forEach((key, value) {
      encoded[key] = value.toJson();
    });
    await prefs.setString(_kMaintenance, jsonEncode(encoded));
  }
}

class MemoryStorage implements KeyValueStorage {
  String? _token;
  bool _darkMode = false;
  String? _apiBaseUrl;
  ParkedSpot? _parkedSpot;
  String? _fcmToken;
  bool _dndEnabled = false;
  int _dndStartMinutes = 60;
  int _dndEndMinutes = 480;
  String? _avatarType;
  String? _profileImagePath;
  Map<String, VehicleMaintenance> _maintenance = {};

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> setToken(String? token) async => _token = token;

  @override
  Future<bool> getDarkMode() async => _darkMode;

  @override
  Future<void> setDarkMode(bool value) async => _darkMode = value;

  @override
  Future<String?> getApiBaseUrl() async => _apiBaseUrl;

  @override
  Future<void> setApiBaseUrl(String? url) async => _apiBaseUrl = url;

  @override
  Future<ParkedSpot?> getParkedSpot() async => _parkedSpot;

  @override
  Future<void> setParkedSpot(ParkedSpot? spot) async => _parkedSpot = spot;

  @override
  Future<String?> getFcmToken() async => _fcmToken;

  @override
  Future<void> setFcmToken(String? fcmToken) async => _fcmToken = fcmToken;

  @override
  Future<bool> getDndEnabled() async => _dndEnabled;

  @override
  Future<void> setDndEnabled(bool value) async => _dndEnabled = value;

  @override
  Future<int> getDndStartMinutes() async => _dndStartMinutes;

  @override
  Future<void> setDndStartMinutes(int minutes) async =>
      _dndStartMinutes = minutes;

  @override
  Future<int> getDndEndMinutes() async => _dndEndMinutes;

  @override
  Future<void> setDndEndMinutes(int minutes) async => _dndEndMinutes = minutes;

  @override
  Future<String?> getAvatarBodyType() async => _avatarType;

  @override
  Future<void> setAvatarBodyType(String? typeId) async => _avatarType = typeId;

  @override
  Future<String?> getProfileImagePath() async => _profileImagePath;

  @override
  Future<void> setProfileImagePath(String? path) async =>
      _profileImagePath = path;

  @override
  Future<Map<String, VehicleMaintenance>> getMaintenanceMap() async =>
      Map.of(_maintenance);

  @override
  Future<void> setMaintenanceMap(Map<String, VehicleMaintenance> map) async =>
      _maintenance = Map.of(map);
}
