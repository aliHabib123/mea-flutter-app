import 'package:mea_mobile/models/reservation_model.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'dart:developer' as developer;

class ReservationService {
  final ApiService _apiService = ApiService();

  /// Fetches all active reservations
  Future<List<ReservationModel>> getReservations() async {
    try {
      final response = await _apiService.get('/api/reservations');
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> reservationsJson = response['data'];
        return reservationsJson
            .map((json) => ReservationModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load reservations: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      developer.log('Error fetching reservations: $e');
      rethrow;
    }
  }
}
