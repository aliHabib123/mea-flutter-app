import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class PersonalScheduleScreen extends StatelessWidget {
  const PersonalScheduleScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const PersonalScheduleContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'PERSONAL SCHEDULE',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
      // Optionally, you can pass user and onSearch if needed
    );
  }
}

class PersonalSchedule {
  final int id;
  final String? title;
  final String imageUrl;
  final int? month;
  final String? monthName;
  final int? year;
  final String? notes;
  final String createdAt;

  PersonalSchedule({
    required this.id,
    this.title,
    required this.imageUrl,
    this.month,
    this.monthName,
    this.year,
    this.notes,
    required this.createdAt,
  });

  factory PersonalSchedule.fromJson(Map<String, dynamic> json) {
    return PersonalSchedule(
      id: json['id'],
      title: json['title'],
      imageUrl: json['image_url'],
      month: json['month'],
      monthName: json['month_name'],
      year: json['year'],
      notes: json['notes'],
      createdAt: json['created_at'],
    );
  }
}

class PersonalScheduleContent extends StatefulWidget {
  const PersonalScheduleContent({super.key});

  @override
  State<PersonalScheduleContent> createState() =>
      _PersonalScheduleContentState();
}

class _PersonalScheduleContentState extends State<PersonalScheduleContent> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  // final TextEditingController _titleController = TextEditingController();
  // final TextEditingController _notesController = TextEditingController();

  // State variables
  List<PersonalSchedule> _schedules = [];
  bool _isLoading = true;
  bool _isUploading = false;
  String? _errorMessage;
  int _currentIndex = 0;
  File? _selectedImage;
  // int _selectedMonth = DateTime.now().month;
  // int _selectedYear = DateTime.now().year;

  final PageController _pageController = PageController();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  @override
  void dispose() {
    // _titleController.dispose();
    // _notesController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchSchedules() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _apiService.get('/api/personal-schedules');

      // Check if widget is still mounted before updating state
      if (!mounted) return;

      if (data != null && data['success'] == true && data['data'] != null) {
        final List<dynamic> schedulesJson = data['data'];
        setState(() {
          _schedules =
              schedulesJson
                  .map((json) => PersonalSchedule.fromJson(json))
                  .toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              data != null && data['message'] != null
                  ? data['message']
                  : 'No schedules found';
          _isLoading = false;
        });
      }
    } catch (e) {
      // Check if widget is still mounted before updating state
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _uploadSchedule() async {
    if (_formKey.currentState!.validate() && _selectedImage != null) {
      setState(() {
        _isUploading = true;
      });

      try {
        // Create form data
        final formData = FormData.fromMap({
          // 'title': _titleController.text,
          'image': await MultipartFile.fromFile(_selectedImage!.path),
          // 'month': _selectedMonth,
          // 'year': _selectedYear,
          //'notes': _notesController.text,
        });

        // Upload the schedule
        final data = await _apiService.post(
          '/api/personal-schedules',
          data: formData,
        );

        // Check if widget is still mounted before updating state
        if (!mounted) return;

        if (data != null && data['success'] == true) {
          // Clear form and refresh schedules
          // _titleController.clear();
          // _notesController.clear();
          setState(() {
            _selectedImage = null;
            _isUploading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Schedule uploaded successfully')),
          );

          // Refresh the schedules list
          _fetchSchedules();
        } else {
          setState(() {
            _isUploading = false;
            _errorMessage =
                data != null && data['message'] != null
                    ? data['message']
                    : 'Failed to upload schedule';
          });
        }
      } catch (e) {
        // Check if widget is still mounted before updating state
        if (!mounted) return;

        setState(() {
          _isUploading = false;
          _errorMessage = 'Error: ${e.toString()}';
        });
      }
    }
  }

  void _nextSchedule() {
    if (_schedules.isNotEmpty && _currentIndex < _schedules.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousSchedule() {
    if (_schedules.isNotEmpty && _currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Schedule Viewer Section
          _buildScheduleViewer(),

          const SizedBox(height: 20),

          // Upload Form Section
          _buildUploadForm(),

          // Bottom padding to avoid overlap with navigation bar
          const SizedBox(height: 140),
        ],
      ),
    );
  }

  Widget _buildScheduleViewer() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            _errorMessage!,
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.red),
          ),
        ),
      );
    }

    if (_schedules.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No schedules found.',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Upload your first schedule below.',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Schedule title and date
        Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _previousSchedule,
                icon: const Icon(Icons.arrow_back_ios),
                color: _currentIndex > 0 ? Colors.black : Colors.grey,
              ),
              Text(
                DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _nextSchedule,
                icon: const Icon(Icons.arrow_forward_ios),
                color:
                    _currentIndex < _schedules.length - 1
                        ? Colors.black
                        : Colors.grey,
              ),
            ],
          ),
        ),

        // Schedule image slider (tappable for fullscreen)
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => Dialog(
                insetPadding: EdgeInsets.zero,
                backgroundColor: Colors.black,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: PhotoViewGallery.builder(
                    scrollPhysics: const BouncingScrollPhysics(),
                    builder: (BuildContext context, int index) {
                      final schedule = _schedules[index];
                      return PhotoViewGalleryPageOptions(
                        imageProvider: NetworkImage(schedule.imageUrl),
                        initialScale: PhotoViewComputedScale.contained,
                        minScale: PhotoViewComputedScale.contained * 0.8,
                        maxScale: PhotoViewComputedScale.covered * 2.0,
                        heroAttributes: PhotoViewHeroAttributes(tag: schedule.id),
                      );
                    },
                    itemCount: _schedules.length,
                    pageController: PageController(initialPage: _currentIndex),
                    backgroundDecoration: const BoxDecoration(color: Colors.black),
                    loadingBuilder: (context, event) => Center(
                      child: CircularProgressIndicator(
                        value: event == null
                            ? 0
                            : event.cumulativeBytesLoaded /
                                (event.expectedTotalBytes ?? 1),
                        color: AppTheme.meaRed,
                      ),
                    ),
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                  ),
                ),
              ),
            );
          },
          child: Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              builder: (BuildContext context, int index) {
                final schedule = _schedules[index];
                return PhotoViewGalleryPageOptions(
                  imageProvider: NetworkImage(schedule.imageUrl),
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.contained * 0.8,
                  maxScale: PhotoViewComputedScale.covered * 2.0,
                  heroAttributes: PhotoViewHeroAttributes(tag: schedule.id),
                );
              },
              itemCount: _schedules.length,
              backgroundDecoration: const BoxDecoration(color: Colors.white),
              pageController: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              loadingBuilder: (context, event) => Center(
                child: CircularProgressIndicator(
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded /
                          (event.expectedTotalBytes ?? 1),
                  color: AppTheme.meaRed,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // --- Notes display commented out for simplification. Restore if needed. ---
        // if (_schedules[_currentIndex].notes != null &&
        //     _schedules[_currentIndex].notes!.isNotEmpty)
        //   Padding(
        //     padding: const EdgeInsets.symmetric(horizontal: 16.0),
        //     child: Text(
        //       'Notes: ${_schedules[_currentIndex].notes}',
        //       style: GoogleFonts.poppins(fontSize: 14),
        //     ),
        //   ),
        // --- End notes display ---
      ],
    );
  }

  Widget _buildUploadForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section title
            Text(
              'ADD SCHEDULE',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Image selection
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[200], // Light grey background
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(0),
                              child: Image.file(_selectedImage!, fit: BoxFit.cover),
                            )
                          : Center(
                              child: Text(
                                'Choose image',
                                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _uploadSchedule,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRedSecondary,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                        ),
                      ),
                      child: _isUploading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              'SUBMIT SCHEDULE',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title field
            // TextFormField(
            //   controller: _titleController,
            //   style: GoogleFonts.poppins(fontSize: 14),
            //   decoration: InputDecoration(
            //     labelText: 'Title',
            //     labelStyle: GoogleFonts.poppins(fontSize: 14),
            //     border: const OutlineInputBorder(
            //       borderRadius: BorderRadius.zero,
            //     ),
            //     contentPadding: const EdgeInsets.symmetric(
            //       horizontal: 12,
            //       vertical: 12,
            //     ),
            //   ),
            //   validator: (value) {
            //     if (value == null || value.isEmpty) {
            //       return 'Please enter a title';
            //     }
            //     return null;
            //   },
            // ),
            // const SizedBox(height: 16),

            // Month and Year fields in a row
            // Row(
            //   children: [
            //     // Month dropdown
            //     Expanded(
            //       child: DropdownButtonFormField<int>(
            //         value: _selectedMonth,
            //         decoration: InputDecoration(
            //           labelText: 'Month',
            //           labelStyle: GoogleFonts.poppins(fontSize: 14),
            //           border: const OutlineInputBorder(
            //             borderRadius: BorderRadius.zero,
            //           ),
            //           contentPadding: const EdgeInsets.symmetric(
            //             horizontal: 12,
            //             vertical: 12,
            //           ),
            //         ),
            //         items: List.generate(12, (index) {
            //           final month = index + 1;
            //           return DropdownMenuItem<int>(
            //             value: month,
            //             child: Text(
            //               DateFormat('MMMM').format(DateTime(2022, month)),
            //               style: GoogleFonts.poppins(fontSize: 14),
            //             ),
            //           );
            //         }),
            //         onChanged: (value) {
            //           if (value != null) {
            //             setState(() {
            //               _selectedMonth = value;
            //             });
            //           }
            //         },
            //       ),
            //     ),
            //     const SizedBox(width: 16),
            //     // Year dropdown
            //     Expanded(
            //       child: DropdownButtonFormField<int>(
            //         value: _selectedYear,
            //         decoration: InputDecoration(
            //           labelText: 'Year',
            //           labelStyle: GoogleFonts.poppins(fontSize: 14),
            //           border: const OutlineInputBorder(
            //             borderRadius: BorderRadius.zero,
            //           ),
            //           contentPadding: const EdgeInsets.symmetric(
            //             horizontal: 12,
            //             vertical: 12,
            //           ),
            //         ),
            //         items: List.generate(5, (index) {
            //           final year = DateTime.now().year - 2 + index;
            //           return DropdownMenuItem<int>(
            //             value: year,
            //             child: Text(
            //               year.toString(),
            //               style: GoogleFonts.poppins(fontSize: 14),
            //             ),
            //           );
            //         }),
            //         onChanged: (value) {
            //           if (value != null) {
            //             setState(() {
            //               _selectedYear = value;
            //             });
            //           }
            //         },
            //       ),
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 16),

            // --- Notes field commented out for simplification. Restore if needed. ---
            // TextFormField(
            //   controller: _notesController,
            //   style: GoogleFonts.poppins(fontSize: 14),
            //   decoration: InputDecoration(
            //     labelText: 'Notes',
            //     labelStyle: GoogleFonts.poppins(fontSize: 14),
            //     border: const OutlineInputBorder(
            //       borderRadius: BorderRadius.zero,
            //     ),
            //     contentPadding: const EdgeInsets.symmetric(
            //       horizontal: 12,
            //       vertical: 12,
            //     ),
            //     alignLabelWithHint: true,
            //   ),
            //   maxLines: 3,
            // ),
            // const SizedBox(height: 24),
            // --- End notes field ---


          ],
        ),
      ),
    );
  }
}
