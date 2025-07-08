import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import '../../constants/app_constants.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/constants/app_constants.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:mea_mobile/widgets/duration_selector.dart';

class MutualScreen extends StatelessWidget {
  const MutualScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const MutualContent();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MEAScreenWrapper(
          title: 'MUTUAL PLATFORM',
          selectedIndex: -1, // Use -1 to indicate this is a drawer screen
          onBottomNavItemTapped: (index) {
            // Navigate to the appropriate screen based on the index
            if (index == 0) {
              Navigator.of(context).pushReplacementNamed('/home');
            } else if (index == 1) {
              Navigator.of(context).pushReplacementNamed('/cabin-crew-sales');
            } else if (index == 2) {
              Navigator.of(context).pushReplacementNamed('/offers');
            } else if (index == 3) {
              Navigator.of(context).pushReplacementNamed('/services');
            } else if (index == 4) {
              Navigator.of(context).pushReplacementNamed('/account');
            }
          },
          child: getContent(),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 24),
            child: FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateMutualScreen(),
                  ),
                );
                // Optionally: trigger a refresh in MutualContent if result == true
              },
              backgroundColor: AppTheme.meaBlue,
              child: const Icon(Icons.add, color: Colors.white, size: 32),
            ),
          ),
        ),
      ],
    );
  }
}

class CreateMutualScreen extends StatefulWidget {
  const CreateMutualScreen({super.key});

  @override
  State<CreateMutualScreen> createState() => _CreateMutualScreenState();
}

class _CreateMutualScreenState extends State<CreateMutualScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _flightDate;
  // Flight time field hidden from UI but kept in state as null
  // to maintain compatibility with API that might expect it
  // TimeOfDay? _flightTime;
  final _flightNumberController = TextEditingController();
  final _descriptionController = TextEditingController();
  File? _imageFile;
  bool _isLoading = false;
  Duration _duration = Duration(hours: 1); // Default 1 hour duration

  String? _selectedPositionId;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _flightDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final authService = AuthService();
      await authService.getToken(); // Ensure user is authenticated
      final apiService = ApiService();

      final dateStr =
          "${_flightDate!.year.toString().padLeft(4, '0')}-${_flightDate!.month.toString().padLeft(2, '0')}-${_flightDate!.day.toString().padLeft(2, '0')}";
      // Set a default value for time since the field is hidden but API might still require it
      const timeStr = '00:00';

      // Extract hours and minutes from duration
      final durationHours = _duration.inHours;
      final durationMinutes = _duration.inMinutes % 60;

      final fields = {
        'user_position_id': _selectedPositionId,
        'flight_date': dateStr,
        'flight_time': timeStr,
        'flight_number': _flightNumberController.text.trim(),
        'description': _descriptionController.text.trim(),
        'hours': durationHours.toString(),
        'minutes': durationMinutes.toString(),
      };
      Map<String, Uint8List>? files;
      if (_imageFile != null) {
        files = {'image': await _imageFile!.readAsBytes()};
      }
      await apiService.postMultipart(
        '/api/mutuals',
        fields: fields,
        files: files,
      );
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      Flushbar(
        message: 'Mutual created successfully!',
        backgroundColor: AppTheme.meaGreen,
        duration: const Duration(milliseconds: 700),
        flushbarPosition: FlushbarPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(8),
        icon: const Icon(Icons.check_circle, color: Colors.white),
        messageColor: Colors.white,
        onStatusChanged: (status) {
          if (status == FlushbarStatus.DISMISSED) {
            Navigator.of(context).pop(true);
          }
        },
      ).show(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create mutual: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _flightNumberController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Mutual')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Position Dropdown
                Text(
                  'Position *',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedPositionId,
                  items:
                      userPositionOptions.map((option) {
                        return DropdownMenuItem<String>(
                          value: option['id'],
                          child: Text(option['display'] ?? ''),
                        );
                      }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPositionId = value;
                    });
                  },
                  validator:
                      (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Flight Date
                Text(
                  'Flight Date *',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _flightDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _flightDate == null
                          ? 'Select date'
                          : "${_flightDate!.year}-${_flightDate!.month.toString().padLeft(2, '0')}-${_flightDate!.day.toString().padLeft(2, '0')}",
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Flight Time field removed
                const SizedBox(height: 0),

                // Duration
                Text(
                  'Duration',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                DurationSelector(
                  initialDuration: _duration,
                  onChanged: (duration) {
                    setState(() {
                      _duration = duration;
                    });
                  },
                ),
                const SizedBox(height: 18),
                // Flight Number
                TextFormField(
                  controller: _flightNumberController,
                  decoration: InputDecoration(
                    labelText: 'Flight Number *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  validator:
                      (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 18),
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                  validator:
                      (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 18),
                // Image
                Text(
                  'Image (optional)',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.upload),
                      label: const Text('Choose Image'),
                    ),
                    const SizedBox(width: 12),
                    if (_imageFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(
                          _imageFile!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(
                              'Submit',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MutualItem {
  final String name;
  final String staffNo;
  final String title;
  final String? positionId; // The id (as string) of the position
  final String date;
  final String time;
  final String flightNo;
  final String description;
  final String? imageUrl;
  final String? phone;
  final int? hours;
  final int? minutes;

  MutualItem({
    required this.name,
    required this.staffNo,
    required this.title,
    required this.positionId,
    required this.date,
    required this.time,
    required this.flightNo,
    required this.description,
    this.imageUrl,
    this.phone,
    this.hours,
    this.minutes,
  });
}

class MutualContent extends StatefulWidget {
  const MutualContent({super.key});

  @override
  State<MutualContent> createState() => _MutualContentState();
}

class _MutualContentState extends State<MutualContent> {
  Future<List<MutualItem>> _fetchMutuals() async {
    final authService = AuthService();
    final user = await authService.getCurrentUser();
    final userPosition = user?.userPosition ?? '';
    debugPrint('User position: $userPosition');
    List<String> userPositionsToSend;
    if (userPosition == 'ccs' || userPosition == 'ilm') {
      userPositionsToSend = ['ccs', 'ilm'];
    } else if (userPosition.isNotEmpty) {
      userPositionsToSend = [userPosition];
    } else {
      userPositionsToSend = [];
    }

    final apiService = ApiService();
    final response = await apiService.get(
      '/api/mutuals',
      queryParams: {
        // 'user_type[]': userType.isNotEmpty ? [userType] : [],
        'user_position[]': userPositionsToSend,
      },
    );

    final List<dynamic> data = response['data']['data'];
    return data
        .map(
          (item) => MutualItem(
            name: item['user_name'] ?? '',
            staffNo: item['staff_no'] ?? '',
            title: item['user_type'] ?? '',
            positionId: item['user_position_id']?.toString(),
            date:
                item['flight_date'] != null
                    ? item['flight_date'].toString().split('T').first
                    : '',
            time: item['flight_time'] ?? '',
            flightNo: item['flight_number'] ?? '',
            description: item['description'] ?? '',
            imageUrl: item['image'],
            phone: item['phone'],
            hours:
                item['hours'] != null
                    ? int.tryParse(item['hours'].toString())
                    : null,
            minutes:
                item['minutes'] != null
                    ? int.tryParse(item['minutes'].toString())
                    : null,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                // icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Mutual'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.meaRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 10,
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  minimumSize: const Size(0, 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateMutualScreen(),
                    ),
                  );
                  setState(() {}); // Refresh list after possible creation
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<MutualItem>>(
            future: _fetchMutuals(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Show shimmer placeholders while loading
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      3,
                      (i) => _buildShimmerMutualCard(i + 1),
                    )..add(const SizedBox(height: 100)),
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(child: Text('Failed to load mutuals'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No mutuals found'));
              }
              final mutualItems = snapshot.data!;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < mutualItems.length; i++)
                      _buildMutualCard(i + 1, mutualItems[i]),
                    const SizedBox(height: 100),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 50),
      ],
    );
  }

  String _mapUserType(String userType) {
    switch (userType.toLowerCase()) {
      case 'cabin-crew':
        return 'Cabin Crew';
      case 'ilm':
        return 'ILM';
      case 'supervisor':
        return 'Supervisor';
      default:
        return userType;
    }
  }

  String _getPositionDisplay(String? positionId) {
    if (positionId == null) return '';
    final position = userPositionOptions.firstWhere(
      (element) => element['id'] == positionId,
      orElse: () => {'display': '', 'value': '', 'id': ''},
    );
    return position['display'] ?? '';
  }

  String _formatDuration(int? hours, int? minutes) {
    if (hours == null && minutes == null) {
      return 'Not specified';
    }

    List<String> parts = [];
    if (hours != null && hours > 0) {
      parts.add('$hours ${hours == 1 ? 'hour' : 'hours'}');
    }
    if (minutes != null && minutes > 0) {
      parts.add('$minutes ${minutes == 1 ? 'minute' : 'minutes'}');
    }

    return parts.isEmpty ? 'Not specified' : parts.join(' ');
  }

  Widget _buildMutualCard(int index, MutualItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: const Color(0xFFEDEDED),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 10.0,
            ),
            color: AppTheme.meaBlue,
            child: Text(
              'MUTUAL $index',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name row
                _buildInfoRow('NAME', item.name),
                const SizedBox(height: 8),

                // Staff No row
                _buildInfoRow('STAFF NO', item.staffNo),
                const SizedBox(height: 8),

                // Title row
                _buildInfoRow('TITLE', _mapUserType(item.title)),
                const SizedBox(height: 8),

                // Position row
                _buildInfoRow('POSITION', _getPositionDisplay(item.positionId)),
                const SizedBox(height: 8),

                // Date row
                _buildInfoRow('DATE', item.date),
                const SizedBox(height: 8),

                // Time row removed
                // _buildInfoRow('TIME', item.time),
                // const SizedBox(height: 8),

                // Flight No row
                _buildInfoRow('FLIGHT NO.', item.flightNo),
                const SizedBox(height: 8),

                // Duration row
                _buildInfoRow(
                  'DURATION',
                  _formatDuration(item.hours, item.minutes),
                ),
                const SizedBox(height: 8),

                // Description row
                _buildInfoRow('DESCRIPTION', item.description),
                const SizedBox(height: 16),

                // Contact button and View Schedule link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        _launchWhatsApp(item.phone!);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'CONTACT',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          showGeneralDialog(
                            context: context,
                            barrierDismissible: true,
                            barrierLabel: "Close",
                            pageBuilder: (context, _, __) {
                              return GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  color: Colors.black.withValues(
                                    red: 0,
                                    green: 0,
                                    blue: 0,
                                    alpha: 0.95,
                                  ),
                                  width: double.infinity,
                                  height: double.infinity,
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: InteractiveViewer(
                                          minScale: 0.5,
                                          maxScale: 4.0,
                                          child: Image.network(
                                            item.imageUrl!,
                                            fit: BoxFit.contain,
                                            width: double.infinity,
                                            height: double.infinity,
                                            loadingBuilder: (
                                              ctx,
                                              child,
                                              progress,
                                            ) {
                                              if (progress == null) {
                                                return child;
                                              }
                                              return Center(
                                                child: CircularProgressIndicator(
                                                  value:
                                                      progress.expectedTotalBytes !=
                                                              null
                                                          ? progress
                                                                  .cumulativeBytesLoaded /
                                                              progress
                                                                  .expectedTotalBytes!
                                                          : null,
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (ctx, error, stack) =>
                                                    Container(
                                                      color: Colors.grey[900],
                                                      child: const Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 40,
                                        right: 30,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                          onPressed:
                                              () => Navigator.of(context).pop(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        child: Text(
                          'View Schedule',
                          style: GoogleFonts.poppins(
                            color: AppTheme.meaBlue,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  // Shimmer card for loading state
  Widget _buildShimmerMutualCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: const Color(0xFFEDEDED),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 10.0,
            ),
            color: AppTheme.meaBlue,
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 18,
                width: 100,
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                7,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 16,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                ),
              )..add(
                Align(
                  alignment: Alignment.centerLeft,
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 36,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Function to launch WhatsApp with the given phone number
  void _launchWhatsApp(String phoneNumber) async {
    final Uri whatsappUrl = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $whatsappUrl';
    }
  }
}
