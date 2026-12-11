import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String productionBaseUrl = 'https://parkzone.keremdemirgun.com.tr';

  static String get defaultBaseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return normalizeBaseUrl(_envBaseUrl);
    }
    return productionBaseUrl;
  }

  static String get localBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String normalizeBaseUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return defaultBaseUrl;
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
