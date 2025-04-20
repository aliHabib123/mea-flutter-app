import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mea_mobile/models/poll/poll_model.dart';
import 'package:mea_mobile/services/api/api_constants.dart';

class PollsService {
  
  // Get active polls
  Future<PollPagination> getPolls({int page = 1, int perPage = 10}) async {
    final url = '${ApiConstants.baseUrl}/api/polls?page=$page&per_page=$perPage';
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
        print('Polls API Response Status: ${response.statusCode}');
      }
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (kDebugMode) {
          print('Polls API Response: $data');
        }
        
        final result = PollPagination.fromJson(data);
        
        if (kDebugMode) {
          print('Parsed ${result.polls.length} polls');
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
  
  // Submit a vote for a poll option
  Future<bool> submitVote(int pollId, int optionId) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/polls/$pollId/vote'),
      headers: {
        'X-API-Key': ApiConstants.apiKey,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'option_id': optionId,
      }),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return jsonData['success'] == true;
    } else {
      throw Exception('Failed to submit vote: ${response.statusCode}');
    }
  }
}
