import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/complaint/transport_complaint_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';
import 'package:mea_mobile/widgets/keyboard_actions_text_field.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class TransportComplaintScreen extends StatelessWidget {
  const TransportComplaintScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const TransportComplaintContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'TRANSPORT COMPLAINT',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class TransportComplaintContent extends StatefulWidget {
  const TransportComplaintContent({super.key});

  @override
  State<TransportComplaintContent> createState() =>
      _TransportComplaintContentState();
}

class _TransportComplaintContentState extends State<TransportComplaintContent>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _driverNameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _flightNumberController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Focus nodes for keyboard actions
  final FocusNode _flightNumberFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();

  late TabController _tabController;
  bool _isInbound = true; // Track which tab is selected

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _isInbound = _tabController.index == 0;
      });
    });
  }

  @override
  void dispose() {
    _driverNameController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _flightNumberController.dispose();
    _descriptionController.dispose();
    _flightNumberFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    if (_formKey.currentState!.validate()) {
      // Show loading indicator
      _showLoadingIndicator();

      try {
        // Format date from DD/MM/YYYY to YYYY-MM-DD for API
        final dateParts = _dateController.text.split('/');
        final formattedDate = '${dateParts[2]}-${dateParts[1].padLeft(2, '0')}-${dateParts[0].padLeft(2, '0')}'; 

        // Format time to H:i format (24-hour format with hours and minutes)
        String formattedTime;
        final timeText = _timeController.text.trim();
        
        // Check if time is in AM/PM format
        if (timeText.contains('AM') || timeText.contains('PM')) {
          final timeParts = timeText.split(' ');
          final hourMinute = timeParts[0].split(':');
          int hour = int.parse(hourMinute[0]);
          final minute = hourMinute[1];
          
          // Convert to 24-hour format
          if (timeParts[1] == 'PM' && hour < 12) {
            hour += 12;
          } else if (timeParts[1] == 'AM' && hour == 12) {
            hour = 0;
          }
          
          formattedTime = '${hour.toString().padLeft(2, '0')}:$minute';
        } else {
          // If already in 24-hour format, just use it
          formattedTime = timeText;
        }

        // Create transport complaint service instance
        final transportComplaintService = TransportComplaintService();

        // Call API to submit transport complaint
        final response = await transportComplaintService.submitTransportComplaint(
          type: _isInbound ? 'Inbound' : 'Outbound',
          driverName: _driverNameController.text.trim(),
          date: formattedDate,
          time: formattedTime,
          flightNumber: _flightNumberController.text.trim(),
          description: _descriptionController.text.trim(),
        );

        // Check if widget is still mounted after async operation
        if (!mounted) return;

        // Close loading dialog
        _dismissLoadingIndicator();

        // Show success or error message based on response
        if (response['success']) {
          // Use the helper method to show success message
          await _showSuccess(response['message']);

          // Clear form on success
          _driverNameController.clear();
          _dateController.clear();
          _timeController.clear();
          _flightNumberController.clear();
          _descriptionController.clear();
        } else {
          // Use the helper method to show error message
          await _showError(response['message']);
        }
      } catch (e) {
        // Check if widget is still mounted after async operation
        if (!mounted) return;
        
        // Close loading dialog
        _dismissLoadingIndicator();
        
        // Show error message
        await _showError('Error: ${e.toString()}');
      }
    }
  }
  
  // Helper method to show loading indicator
  void _showLoadingIndicator() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
  
  // Helper method to dismiss loading indicator
  void _dismissLoadingIndicator() {
    Navigator.of(context).pop();
  }
  
  // Helper method to show success message
  Future<void> _showSuccess(String message) async {
    if (!mounted) return;
    await showSuccessFlushbar(context, message);
  }
  
  // Helper method to show error message
  Future<void> _showError(String message) async {
    if (!mounted) return;
    await showErrorFlushbar(context, message);
  }

  void _selectDate(BuildContext context) {
    final DateTime now = DateTime.now();
    
    // Use a separate method to handle the async operation
    _handleDateSelection(context, now);
  }
  
  // This method handles the async date picker operation
  Future<void> _handleDateSelection(BuildContext context, DateTime now) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    
    // Check if widget is still mounted after async operation
    if (!mounted) return;
    
    if (picked != null) {
      setState(() {
        _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  void _selectTime(BuildContext context) {
    // Capture the context before any async operations
    final TimeOfDay initialTime = TimeOfDay.now();
    
    // Use a separate method to handle the async operation
    _handleTimeSelection(context, initialTime);
  }
  
  // This method handles the async time picker operation
  Future<void> _handleTimeSelection(BuildContext context, TimeOfDay initialTime) async {
    // Check if we're using 24-hour format before any async operations
    final is24HourFormat = MediaQuery.of(context).alwaysUse24HourFormat;
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    
    // Check if widget is still mounted after async operation
    if (!mounted) return;
    
    if (picked != null) {
      // Format the time without using context after async gap
      String formattedTime;
      if (!is24HourFormat) {
        // 12-hour format (e.g., 7:30 AM)
        final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
        final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
        formattedTime = '$hour:${picked.minute.toString().padLeft(2, '0')} $period';
      } else {
        // 24-hour format (e.g., 19:30)
        formattedTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      }
      
      setState(() {
        _timeController.text = formattedTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardActionsForm(
      actions: [
        KeyboardActionsForm.doneButton(
          _flightNumberFocusNode,
          doneButtonColor: Colors.blue,
        ),
        KeyboardActionsForm.doneButton(
          _descriptionFocusNode,
          doneButtonColor: Colors.blue,
        ),
      ],
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header section with navy background - full width
              Container(
                width: double.infinity,
                color: AppTheme.meaBlue,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WE HEAR YOU OUT!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Do you have\na complaint?',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              // Tab bar for inbound/outbound selection
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      child: GestureDetector(
                        onTap: () {
                          _tabController.animateTo(0);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                _isInbound
                                    ? AppTheme.meaGreen
                                    : Colors.grey[200],
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              bottomLeft: Radius.circular(4),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'INBOUND',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _isInbound ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: GestureDetector(
                        onTap: () {
                          _tabController.animateTo(1);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                !_isInbound
                                    ? AppTheme.meaGreen
                                    : Colors.grey[200],
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'OUTBOUND',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: !_isInbound ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form fields section with padding
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Driver's Name field
                    TextFormField(
                      controller: _driverNameController,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Driver\'s Name',
                        labelStyle: GoogleFonts.poppins(fontSize: 14),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        prefixText: '*',
                        prefixStyle: const TextStyle(color: Colors.red),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter driver\'s name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Date and Time fields in a row
                    Row(
                      children: [
                        // Date field (half width)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectDate(context),
                            child: AbsorbPointer(
                              child: TextFormField(
                                controller: _dateController,
                                style: GoogleFonts.poppins(fontSize: 14),
                                decoration: InputDecoration(
                                  labelText: 'Date',
                                  labelStyle: GoogleFonts.poppins(fontSize: 14),
                                  border: const OutlineInputBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  prefixText: '*',
                                  prefixStyle: const TextStyle(
                                    color: Colors.red,
                                  ),
                                  suffixIcon: const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please select a date';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Time field (half width)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectTime(context),
                            child: AbsorbPointer(
                              child: TextFormField(
                                controller: _timeController,
                                style: GoogleFonts.poppins(fontSize: 14),
                                decoration: InputDecoration(
                                  labelText: 'Time',
                                  labelStyle: GoogleFonts.poppins(fontSize: 14),
                                  border: const OutlineInputBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  prefixText: '*',
                                  prefixStyle: const TextStyle(
                                    color: Colors.red,
                                  ),
                                  suffixIcon: const Icon(
                                    Icons.access_time,
                                    size: 18,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please select a time';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Flight Number field
                    TextFormField(
                      controller: _flightNumberController,
                      focusNode: _flightNumberFocusNode,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Flight Number',
                        labelStyle: GoogleFonts.poppins(fontSize: 14),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        prefixText: '*',
                        prefixStyle: const TextStyle(color: Colors.red),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter flight number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description field (multi-line)
                    TextFormField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocusNode,
                      style: GoogleFonts.poppins(fontSize: 14),
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        labelStyle: GoogleFonts.poppins(fontSize: 14),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        prefixText: '*',
                        prefixStyle: const TextStyle(color: Colors.red),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 8,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Submit button
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitComplaint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRed,
                          foregroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                          ),
                        ),
                        child: Text(
                          'SUBMIT COMPLAINT',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
