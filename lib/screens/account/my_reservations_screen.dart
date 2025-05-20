import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/services/reservation/reservation_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

class MyReservationsScreen extends StatelessWidget {
  const MyReservationsScreen({super.key});

  // Static method to get just the content without the wrapper
  static Widget getContent() {
    return const MyReservationsContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'MY RESERVATIONS',
      selectedIndex: 0,
      // onBottomNavItemTapped: (index) {},
      onBottomNavItemTapped: (index) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: getContent(),
    );
  }
}

class MyReservationsContent extends StatefulWidget {
  const MyReservationsContent({super.key});

  @override
  State<MyReservationsContent> createState() => _MyReservationsContentState();
}

class _MyReservationsContentState extends State<MyReservationsContent> {
  final ReservationService _reservationService = ReservationService();
  late Future<List<UserReservationModel>> _reservationsFuture;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      // Use the reservation service to fetch user reservations
      _reservationsFuture = _reservationService.getUserReservations().then((
        data,
      ) {
        // Convert the dynamic data to UserReservationModel objects
        return data.map<UserReservationModel>((json) {
          return UserReservationModel.fromJson(json);
        }).toList();
      });
    });
  }

  Future<void> _refreshReservations() async {
    setState(() {
      _loadReservations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshReservations,
      color: AppTheme.meaRed,
      child: FutureBuilder<List<UserReservationModel>>(
        future: _reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppTheme.meaRed,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading reservations',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _refreshReservations,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Try Again',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.event_busy, color: Colors.grey, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      'No Reservations Found',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You haven\'t made any reservations yet.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          } else {
            return _buildReservationsList(snapshot.data!);
          }
        },
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReservationsList(List<UserReservationModel> reservations) {
    // Calculate bottom padding to avoid navigation bar overlap
    final bottomPadding = MediaQuery.of(context).padding.bottom + 50.0;

    return ListView.builder(
      // Use EdgeInsets.fromLTRB to only modify bottom padding while keeping the rest at 16
      padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, bottomPadding),
      itemCount: reservations.length,
      itemBuilder: (context, index) {
        final reservation = reservations[index];
        return _buildReservationCard(reservation);
      },
    );
  }

  Widget _buildReservationCard(UserReservationModel reservation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event title
            Text(
              reservation.title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            // Reservation date
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  DateFormat(
                    'EEEE, MMMM d, yyyy • h:mm a',
                  ).format(reservation.reservationDate),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Table name
            Row(
              children: [
                const Icon(Icons.table_bar, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  reservation.tableName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Number of guests
            Row(
              children: [
                const Icon(Icons.people, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${reservation.numberOfGuests} ${reservation.numberOfGuests == 1 ? 'Guest' : 'Guests'}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Guest names
            if (reservation.guestNames.isNotEmpty) ...[
              Text(
                'Guests:',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    reservation.guestNames.map((name) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 12),
            ],

            // Seatmap button
            if (reservation.seatmapImageUrl != null)
              InkWell(
                onTap:
                    () => _showSeatmapDialog(
                      context,
                      reservation.seatmapImageUrl!,
                    ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.meaBlue.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.meaBlue.withAlpha(75)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.map, size: 16, color: AppTheme.meaBlue),
                      const SizedBox(width: 8),
                      Text(
                        'View Seatmap',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.meaBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSeatmapDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Seatmap',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                    ),
                    child: PhotoView(
                      imageProvider: NetworkImage(imageUrl),
                      minScale: PhotoViewComputedScale.contained,
                      maxScale: PhotoViewComputedScale.covered * 2,
                      backgroundDecoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class UserReservationModel {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final int numberOfGuests;
  final List<String> guestNames;
  final DateTime reservationDate;
  final String? specialRequests;
  final String status;
  final DateTime createdAt;
  final String tableName;
  final int tableId;
  final int tableCapacity;
  final String title;
  final String? description;
  final String? seatmapImageUrl;

  UserReservationModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.numberOfGuests,
    required this.guestNames,
    required this.reservationDate,
    this.specialRequests,
    required this.status,
    required this.createdAt,
    required this.tableName,
    required this.tableId,
    required this.tableCapacity,
    required this.title,
    this.description,
    this.seatmapImageUrl,
  });

  factory UserReservationModel.fromJson(Map<String, dynamic> json) {
    return UserReservationModel(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      email: json['email'],
      phone: json['phone'],
      numberOfGuests: json['number_of_guests'] ?? 0,
      guestNames: List<String>.from(json['guests_names'] ?? []),
      reservationDate: DateTime.parse(json['reservation_date']),
      specialRequests: json['special_requests'],
      status: json['status'] ?? 'unknown',
      createdAt: DateTime.parse(json['created_at']),
      tableName: json['table']?['name'] ?? 'Unknown Table',
      tableId: json['table']?['id'] ?? 0,
      tableCapacity: json['table']?['capacity'] ?? 0,
      title: json['reservation']?['title'] ?? 'Reservation',
      description: json['reservation']?['description'],
      seatmapImageUrl: json['reservation']?['seatmap_image_url'],
    );
  }
}
