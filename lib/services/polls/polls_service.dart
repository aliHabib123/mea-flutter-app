import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mea_mobile/models/poll/poll_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PollsService {
  // Get active polls
  Future<PollPagination> getPolls({int page = 1, int perPage = 10}) async {
    // Fetch user id from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    String? userId;
    if (userData != null) {
      final userMap = jsonDecode(userData);
      if (userMap is Map && userMap['id'] != null) {
        userId = userMap['id'].toString();
      }
    }
    if (userId == null) {
      throw Exception('User ID not found in SharedPreferences');
    }
    final url = '${ApiConstants.baseUrl}/api/polls?page=$page&per_page=$perPage&user_identifier=$userId';
    if (kDebugMode) {
      print('Fetching polls from: $url');
    }
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'X-API-Key': ApiConstants.apiKey,
          'Accept': 'application/json',
        },
      );
      if (kDebugMode) {
        print('Polls API Response Status: [38;5;11m${response.statusCode}[0m');
      }
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (kDebugMode) {
          print('Polls API Response: $data');
        }
        final result = PollPagination.fromJson(data);
        if (kDebugMode) {
          print('Parsed [38;5;10m${result.polls.length}[0m polls');
        }
        return result;
      } else {
        if (kDebugMode) {
          print('Failed to load polls: ${response.statusCode} - ${response.body}');
        }
        throw Exception('Failed to load polls: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching polls: $e');
      }
      rethrow;
    }
  }

  /// Submit a vote for a poll option using ApiService
  /// 
  /// @param pollId - The ID of the poll
  /// @param optionId - The ID of the selected option
  /// @param userIdentifier - Unique identifier for the user
  /// @param signature - Optional byte data of the user's signature image
  Future<bool> submitVote(int pollId, int optionId, String userIdentifier, {Uint8List? signature}) async {
    final apiService = ApiService();
    try {
      // If signature is provided, use multipart request
      if (signature != null) {
        final response = await apiService.postMultipart(
          '/api/polls/$pollId/vote',
          fields: {
            'poll_option_id': optionId.toString(),
            'user_identifier': userIdentifier,
          },
          files: {
            'signature': signature,
          },
        );
        if (response is Map && response['success'] == true) {
          return true;
        }
        return false;
      } else {
        // If no signature, use regular POST
        final response = await apiService.post(
          '/api/polls/$pollId/vote',
          data: {
            'poll_option_id': optionId,
            'user_identifier': userIdentifier,
          },
        );
        if (response is Map && response['success'] == true) {
          return true;
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error submitting vote: $e');
      }
      rethrow;
    }
  }
}
