import '../core/utils/validators.dart';
import '../models/vehicle.dart';
import 'api_client.dart';

class VehicleApi {
  final ApiClient _client;

  const VehicleApi(this._client);

  Future<VehicleModel> addVehicle({
    required String plate,
    String? label,
  }) async {
    final cleanLabel = label?.trim() ?? '';
    final json = await _client.post(
      '/api/vehicles/add',
      body: {
        'plate': PzValidators.normalizePlate(plate),
        if (cleanLabel.isNotEmpty) 'label': cleanLabel,
      },
    );
    return VehicleModel.fromJson(
      (json['vehicle'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<List<VehicleModel>> getMyVehicles() async {
    final json = await _client.get('/api/vehicles/my-vehicles');
    final raw = json['vehicles'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(VehicleModel.fromJson)
        .toList();
  }

  /// Checks whether a plate is registered in ParkZone without exposing owner identity.
  Future<PlateCheckResult> checkPlate(String plate) async {
    final normalized = PzValidators.normalizePlate(plate);
    final json = await _client.get(
      '/api/vehicles/check/${Uri.encodeComponent(normalized)}',
    );
    return PlateCheckResult.fromJson(json);
  }

  Future<String> deleteVehicle(String id) async {
    final json = await _client.delete(
      '/api/vehicles/${Uri.encodeComponent(id)}',
    );
    return (json['message'] ?? 'Araç kaydı silindi.').toString();
  }
}
