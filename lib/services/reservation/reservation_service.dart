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
  
  /// Fetches user's reservations
  /// 
  /// This will be implemented when the API is provided
  Future<List<dynamic>> getUserReservations() async {
    try {
      // This is a placeholder until the API endpoint is provided
      // Will be replaced with actual API call:
      // final response = await _apiService.get('/api/user/reservations');
      
      // For now, return an empty list
      return [];
      
      // When API is available, uncomment this code:
      /*
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> reservationsJson = response['data'];
        return reservationsJson;
      } else {
        throw Exception('Failed to load user reservations: ${response['message'] ?? 'Unknown error'}');
      }
      */
    } catch (e) {
      developer.log('Error fetching user reservations: $e');
      rethrow;
    }
  }

  /// Submits a new table reservation
  /// 
  /// Parameters:
  /// - reservationId: ID of the event reservation
  /// - tableId: ID of the table being reserved
  /// - numberOfGuests: Number of guests for the reservation
  /// - guestNames: List of guest names
  /// - reservationDate: Date and time of the reservation in format 'YYYY-MM-DD HH:MM:SS'
  /// 
  /// Returns a Map containing the response from the API
  Future<Map<String, dynamic>> submitTableReservation({
    required int reservationId,
    required int tableId,
    required int numberOfGuests,
    required List<String> guestNames,
    required String reservationDate,
    String? name,
    String? email,
    String? phone,
    String? specialRequests,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'reservation_id': reservationId,
        'reservation_table_id': tableId,
        'number_of_guests': numberOfGuests,
        'guests_names': guestNames,
        'reservation_date': reservationDate,
      };

      // Add optional fields if provided
      if (name != null) requestBody['name'] = name;
      if (email != null) requestBody['email'] = email;
      if (phone != null) requestBody['phone'] = phone;
      if (specialRequests != null) requestBody['special_requests'] = specialRequests;

      developer.log('Submitting reservation: $requestBody');
      
      final response = await _apiService.post(
        '/api/reservations/book',
        data: requestBody,
      );
      
      developer.log('Reservation response: $response');
      
      return response;
    } catch (e) {
      developer.log('Error submitting reservation: $e');
      rethrow;
    }
  }
}
