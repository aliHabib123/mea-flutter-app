import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/screens/account/edit_mutual_screen.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class MyMutualsScreen extends StatefulWidget {
  const MyMutualsScreen({super.key});

  @override
  State<MyMutualsScreen> createState() => _MyMutualsScreenState();
}

class _MyMutualsScreenState extends State<MyMutualsScreen> {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  late Future<List<MutualItem>> _mutualsFuture;

  @override
  void initState() {
    super.initState();
    _mutualsFuture = _fetchMyMutuals();
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateString.split('T').first;
    }
  }

  Future<List<MutualItem>> _fetchMyMutuals() async {
    final user = await _authService.getCurrentUser();
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final userId = user.id;
    final userType = user.userTypeString;

    final response = await _apiService.get(
      '/api/mutuals',
      queryParams: {'user_id': userId, 'user_type': userType},
    );

    final List<dynamic> data = response['data']['data'];
    return data
        .map(
          (item) => MutualItem(
            mutualId: item['id'] ?? 0,
            name: item['user_name'] ?? '',
            staffNo: item['staff_no'] ?? '',
            title: item['user_type'] ?? '',
            date:
                item['flight_date'] != null
                    ? _formatDate(item['flight_date'].toString())
                    : '',
            time: item['flight_time'] ?? '',
            flightNo: item['flight_number'] ?? '',
            description: item['description'] ?? '',
            imageUrl: item['image'],
            thumbnailUrl: item['thumbnail_url'],
            phone: item['phone'],
            // Parse hours and minutes from API response
            hours: item['hours'] != null ? int.tryParse(item['hours'].toString()) : null,
            minutes: item['minutes'] != null ? int.tryParse(item['minutes'].toString()) : null,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Mutuals'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<MutualItem>>(
        future: _mutualsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Failed to load mutuals: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('You have no mutuals yet'));
          }

          final mutuals = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: mutuals.length,
            itemBuilder: (context, index) {
              final mutual = mutuals[index];
              return _buildMutualCard(mutual);
            },
          );
        },
      ),
    );
  }

  Widget _buildMutualCard(MutualItem mutual) {
    return InkWell(
      onTap: () async {
        // Get the mutual ID from the image URL if available
        int mutualId = mutual.mutualId;

        // if (mutual.imageUrl != null) {
        //   // Extract ID from URL pattern like /storage/mutuals/{id}/filename.jpg
        //   final urlParts = mutual.imageUrl!.split('/');
        //   for (int i = 0; i < urlParts.length; i++) {
        //     if (urlParts[i] == 'mutuals' && i + 1 < urlParts.length) {
        //       final parsedId = int.tryParse(urlParts[i + 1]);
        //       if (parsedId != null) {
        //         mutualId = parsedId;
        //         break;
        //       }
        //     }
        //   }
        // }

        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) =>
                    EditMutualScreen(mutual: mutual, mutualId: mutualId),
          ),
        );

        // Refresh the list if mutual was updated or deleted
        if (result == true && mounted) {
          setState(() {
            _mutualsFuture = _fetchMyMutuals();
          });
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: AppTheme.meaBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Flight: ${mutual.date} ${mutual.time.isNotEmpty ? ' at ${mutual.time}' : ''}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.flight, size: 16, color: AppTheme.meaBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Flight No: ${mutual.flightNo}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Description:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(mutual.description, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

class MutualItem {
  final int mutualId;
  final String name;
  final String staffNo;
  final String title;
  final String date;
  final String time;
  final String flightNo;
  final String description;
  final String? imageUrl;
  final String? thumbnailUrl;
  final String? phone;
  final int? hours;
  final int? minutes;

  MutualItem({
    required this.mutualId,
    required this.name,
    required this.staffNo,
    required this.title,
    required this.date,
    required this.time,
    required this.flightNo,
    required this.description,
    this.imageUrl,
    this.thumbnailUrl,
    this.phone,
    this.hours,
    this.minutes,
  });
}
