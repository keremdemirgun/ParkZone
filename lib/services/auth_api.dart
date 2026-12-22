import '../core/utils/validators.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import 'api_client.dart';

class AuthResult {
  final String message;
  final String token;
  final UserModel user;
  final VehicleModel? vehicle;

  const AuthResult({
    required this.message,
    required this.token,
    required this.user,
    this.vehicle,
  });
}

class ProfileResult {
  final UserModel user;
  final List<VehicleModel> vehicles;

  const ProfileResult({
    required this.user,
    required this.vehicles,
  });
}

class HealthStatus {
  final String status;
  final String database;

  const HealthStatus({
    required this.status,
    required this.database,
  });

  bool get isHealthy => status == 'ok' && database == 'connected';
}

class AuthApi {
  final ApiClient _client;

  const AuthApi(this._client);

  Future<HealthStatus> checkHealth() async {
    final json = await _client.get('/api/health');
    return HealthStatus(
      status: (json['status'] ?? '').toString(),
      database: (json['database'] ?? '').toString(),
    );
  }

  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? plate,
    String? vehicleLabel,
  }) async {
    final cleanPlate =
    plate != null ? PzValidators.normalizePlate(plate) : '';
    final cleanLabel = vehicleLabel?.trim() ?? '';

    final payload = <String, dynamic>{
      'username': username.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      if (cleanPlate.isNotEmpty) 'plate': cleanPlate,
      if (cleanPlate.isNotEmpty && cleanLabel.isNotEmpty)
        'vehicleLabel': cleanLabel,
    };

    final json = await _client.post('/api/auth/register', body: payload);
    return AuthResult(
      message: (json['message'] ?? 'Kayıt tamamlandı.').toString(),
      token: (json['token'] ?? '').toString(),
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
      vehicle: json['vehicle'] is Map<String, dynamic>
          ? VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>)
          : null,
    );
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _client.post(
      '/api/auth/login',
      body: {
        'identifier': identifier.trim(),
        'password': password,
      },
    );
    return AuthResult(
      message: (json['message'] ?? 'Giriş başarılı.').toString(),
      token: (json['token'] ?? '').toString(),
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  Future<AuthResult> googleLogin(String idToken) async {
    final json = await _client.post(
      '/api/auth/google',
      body: {'idToken': idToken},
    );
    return AuthResult(
      message: (json['message'] ?? 'Giriş başarılı.').toString(),
      token: (json['token'] ?? '').toString(),
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  Future<ProfileResult> me() async {
    final json = await _client.get('/api/auth/me');
    final rawVehicles = json['vehicles'];
    final vehicles = rawVehicles is List
        ? rawVehicles
        .whereType<Map<String, dynamic>>()
        .map(VehicleModel.fromJson)
        .toList()
        : <VehicleModel>[];

    return ProfileResult(
      user: UserModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
      vehicles: vehicles,
    );
  }

  Future<String> updateFcmToken(String fcmToken) async {
    final json = await _client.patch(
      '/api/auth/fcm-token',
      body: {'fcmToken': fcmToken.trim()},
    );
    return (json['message'] ?? "Bildirim token'ı güncellendi.").toString();
  }
}