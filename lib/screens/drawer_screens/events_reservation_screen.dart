import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/reservation_model.dart';
import 'package:mea_mobile/services/reservation/reservation_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

class EventsReservationScreen extends StatelessWidget {
  const EventsReservationScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const EventsReservationContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'EVENTS RESERVATION',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class EventsReservationContent extends StatefulWidget {
  const EventsReservationContent({super.key});

  @override
  State<EventsReservationContent> createState() =>
      _EventsReservationContentState();
}

class _EventsReservationContentState extends State<EventsReservationContent> {
  final ReservationService _reservationService = ReservationService();
  late Future<List<ReservationModel>> _reservationsFuture;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _reservationsFuture = _reservationService.getReservations();
    });
  }

  Future<void> _refreshReservations() async {
    await _loadReservations();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshReservations,
      color: AppTheme.meaRed,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FutureBuilder<List<ReservationModel>>(
                future: _reservationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildShimmerLoading();
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'Error loading events: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text('No events available'),
                      ),
                    );
                  }

                  final events = snapshot.data!;
                  return _buildEventsGrid(events);
                },
              ),
              // Add some bottom padding
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.0,
        children: List.generate(
          4,
          (index) => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildEventsGrid(List<ReservationModel> events) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8, // Adjusted to accommodate title below image
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return GestureDetector(
          onTap: () => _navigateToEventDetail(event),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Event image - in a ClipRRect for rounded corners
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1.0, // Square image
                  child: Image.network(
                    event.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Title below image
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  event.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToEventDetail(ReservationModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventReservationDetailScreen(event: event),
      ),
    );
  }
}

class EventReservationDetailScreen extends StatelessWidget {
  final ReservationModel event;

  const EventReservationDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          event.title,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        // backgroundColor: AppTheme.meaBlue,
        // foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event image
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                event.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 40,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Event details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    event.title,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Description
                  Text(
                    event.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Seat map image with zoom functionality
                  // Text(
                  //   'Seat Map',
                  //   style: GoogleFonts.poppins(
                  //     fontSize: 18,
                  //     fontWeight: FontWeight.w600,
                  //   ),
                  // ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _openZoomableSeatmap(context),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 200),
                            child: Image.network(
                              event.seatmapImageUrl,
                              fit: BoxFit.fitWidth,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 200,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      color: Colors.grey,
                                      size: 40,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        // Zoom indicator
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(
                                red: 0,
                                green: 0,
                                blue: 0,
                                alpha: 128,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.zoom_in,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Available tables
                  // Text(
                  //   'Available Tables',
                  //   style: GoogleFonts.poppins(
                  //     fontSize: 18,
                  //     fontWeight: FontWeight.w600,
                  //   ),
                  // ),
                  const SizedBox(height: 8),
                  _buildTablesList(event.tables),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openZoomableSeatmap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => SeatmapZoomScreen(imageUrl: event.seatmapImageUrl),
      ),
    );
  }

  Widget _buildTablesList(List<ReservationTableModel> tables) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return InkWell(
          onTap: () => _showTableReservationDialog(context, table),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                table.name,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }

  // Format date from YYYY-MM-DD HH:MM:SS to DD/MM/YYYY
  String _formatDate(String dateString) {
    try {
      // Parse the date string
      final dateTime = DateTime.parse(dateString);
      // Format as DD/MM/YYYY
      return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
    } catch (e) {
      // Return original string if parsing fails
      return dateString;
    }
  }

  void _showTableReservationDialog(
    BuildContext context,
    ReservationTableModel table,
  ) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
    
    // Initialize variables
    int? selectedSeats;
    List<TextEditingController> guestControllers = [];
    final ReservationService reservationService = ReservationService();
    bool isSubmitting = false;
    ReservationTableModel updatedTable = table;
    
    try {
      // Fetch the latest table details from the API
      final tableDetails = await reservationService.getTableDetails(table.id);
      
      // Update the table model with the latest data
      updatedTable = ReservationTableModel.fromJson(tableDetails);
      
      // Close loading dialog
      Navigator.of(context).pop();
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show error message
      showErrorFlushbar(
        context,
        'Failed to load table details: ${e.toString()}',
      );
      return; // Exit the method
    }
    
    // Show the reservation dialog with updated table data
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Create controllers for guest names based on selected seats
            if (selectedSeats != null &&
                guestControllers.length != selectedSeats) {
              guestControllers = List.generate(
                selectedSeats!,
                (_) => TextEditingController(),
              );
            }

            return Dialog(
              insetPadding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.025,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dialog header with title and close button - fixed position
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            updatedTable.name,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            color: AppTheme.meaRed,
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Scrollable content area
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // If table is available and has reservations, show them
                              if (updatedTable.isAvailable &&
                                  updatedTable.reservations.isNotEmpty) ...[
                                // Text(
                                //   'Reservations:',
                                //   style: GoogleFonts.poppins(
                                //     fontSize: 18,
                                //     fontWeight: FontWeight.w600,
                                //   ),
                                // ),
                                // const SizedBox(height: 16),

                                // List all reservations for this table
                                ...updatedTable.reservations.map(
                                  (reservation) => Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade400,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          reservation.userName,
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),

                                        Text(
                                          'Date: ${_formatDate(reservation.reservationDate)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // List of guest names
                                        ...reservation.guestsNames.map(
                                          (guestName) => Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8.0,
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.person,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  guestName,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        if (reservation.specialRequests !=
                                                null &&
                                            reservation
                                                .specialRequests!
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Special requests: ${reservation.specialRequests}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],

                              // If table is available, show reservation form
                              if (updatedTable.isAvailable) ...[
                                // Dropdown for selecting number of seats
                                DropdownButtonFormField<int>(
                                  decoration: InputDecoration(
                                    labelText: 'Select number of guests',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(0),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                  ),
                                  value: selectedSeats,
                                  items:
                                      [1, 2].map((int value) {
                                        return DropdownMenuItem<int>(
                                          value: value,
                                          child: Text(
                                            value.toString(),
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                  onChanged: (int? newValue) {
                                    setState(() {
                                      selectedSeats = newValue;
                                    });
                                  },
                                ),

                                // Guest name input fields
                                if (selectedSeats != null) ...[
                                  const SizedBox(height: 24),
                                  ...List.generate(selectedSeats!, (index) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 20,
                                      ),
                                      child: TextField(
                                        controller: guestControllers[index],
                                        decoration: InputDecoration(
                                          labelText:
                                              'Enter Guest Name ${index + 1}',
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              0,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 20,
                                              ),
                                        ),
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                        ),
                                      ),
                                    );
                                  }),
                                ],

                                // Confirm button
                                if (selectedSeats != null) ...[
                                  const SizedBox(height: 16),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.meaGreen,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 8,
                                        ),
                                        minimumSize: const Size(180, 50),
                                      ),
                                      onPressed:
                                          isSubmitting
                                              ? null
                                              : () async {
                                                // Check if all guest names are filled
                                                bool allFilled =
                                                    guestControllers.every(
                                                      (controller) =>
                                                          controller.text
                                                              .trim()
                                                              .isNotEmpty,
                                                    );

                                                if (allFilled) {
                                                  // Set submitting state
                                                  setState(
                                                    () => isSubmitting = true,
                                                  );

                                                  try {
                                                    // Get current date and time in the required format
                                                    final now = DateTime.now();
                                                    // For display we use DD/MM/YYYY but for API we need YYYY-MM-DD HH:MM:SS
                                                    final reservationDate =
                                                        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
                                                        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00';

                                                    // Extract guest names from controllers
                                                    final guestNames =
                                                        guestControllers
                                                            .map(
                                                              (controller) =>
                                                                  controller
                                                                      .text
                                                                      .trim(),
                                                            )
                                                            .toList();

                                                    // Submit reservation to API
                                                    final response =
                                                        await reservationService
                                                            .submitTableReservation(
                                                              reservationId:
                                                                  event.id,
                                                              tableId: updatedTable.id,
                                                              numberOfGuests:
                                                                  selectedSeats!,
                                                              guestNames:
                                                                  guestNames,
                                                              reservationDate:
                                                                  reservationDate,
                                                            );

                                                    // Close dialog
                                                    Navigator.of(context).pop();

                                                    // Check response and show appropriate message
                                                    if (response['success'] ==
                                                        true) {
                                                      showSuccessFlushbar(
                                                        context,
                                                        response['message'] ??
                                                            'Seats reserved successfully!',
                                                      );
                                                    } else {
                                                      showErrorFlushbar(
                                                        context,
                                                        response['message'] ??
                                                            'Failed to reserve seats',
                                                      );
                                                    }
                                                  } catch (e) {
                                                    // Close dialog
                                                    Navigator.of(context).pop();

                                                    // Show error message
                                                    showErrorFlushbar(
                                                      context,
                                                      'Error: ${e.toString()}',
                                                    );
                                                  }
                                                } else {
                                                  // Show error for empty fields
                                                  showErrorFlushbar(
                                                    context,
                                                    'Please enter all guest names',
                                                  );
                                                }
                                              },
                                      child:
                                          isSubmitting
                                              ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                              : Text(
                                                'Confirm seats selection',
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 14,
                                                ),
                                              ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// A screen that displays a zoomable seatmap image
class SeatmapZoomScreen extends StatelessWidget {
  final String imageUrl;

  const SeatmapZoomScreen({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Seat Map',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        backgroundColor: AppTheme.meaBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: Colors.black,
        child: PhotoView(
          imageProvider: NetworkImage(imageUrl),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 2,
          initialScale: PhotoViewComputedScale.contained,
          backgroundDecoration: const BoxDecoration(color: Colors.black),
          loadingBuilder:
              (context, event) => Center(
                child: CircularProgressIndicator(
                  value:
                      event?.expectedTotalBytes != null
                          ? (event!.cumulativeBytesLoaded /
                              event.expectedTotalBytes!)
                          : null,
                  color: AppTheme.meaRed,
                ),
              ),
          errorBuilder:
              (context, error, stackTrace) => Container(
                color: Colors.grey[900],
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
