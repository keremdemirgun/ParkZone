import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/parked_spot.dart';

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
}

class SharedPrefsStorage implements KeyValueStorage {
  static const _kToken = 'pz_jwt_token';
  static const _kDarkMode = 'pz_dark_mode';
  static const _kApiBaseUrl = 'pz_api_base_url';
  static const _kParkedSpot = 'pz_parked_spot';
  static const _kFcmToken = 'pz_fcm_token';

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
}

class MemoryStorage implements KeyValueStorage {
  String? _token;
  bool _darkMode = false;
  String? _apiBaseUrl;
  ParkedSpot? _parkedSpot;
  String? _fcmToken;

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
}
