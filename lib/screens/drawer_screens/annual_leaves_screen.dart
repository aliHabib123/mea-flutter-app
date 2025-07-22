import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:mea_mobile/services/annual_leaves_service.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';

class AnnualLeavesScreen extends StatelessWidget {
  const AnnualLeavesScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return _AnnualLeavesContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'ANNUAL LEAVES',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: _AnnualLeavesContent(),
    );
  }
}

class _AnnualLeavesContent extends StatefulWidget {
  @override
  State<_AnnualLeavesContent> createState() => _AnnualLeavesContentState();
}

class _AnnualLeavesContentState extends State<_AnnualLeavesContent> {
  List<Map<String, dynamic>> _leaves = [];
  bool _isLoading = true;
  String? _holidaysTaken;
  String? _remainingDays;

  @override
  void initState() {
    super.initState();
    _fetchAnnualLeaves();
  }

  Future<void> _fetchAnnualLeaves() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final apiKey = ApiConstants.apiKey;
      final jwtToken = await AuthService().getToken();
      if (jwtToken == null) return;
      final service = AnnualLeavesService(apiKey: apiKey, jwtToken: jwtToken);
      final response = await service.getAnnualLeaves();
      if (response['success'] == true && response['data'] != null) {
        if (!mounted) return;
        setState(() {
          _leaves = List<Map<String, dynamic>>.from(response['data']['leaves']);
          _holidaysTaken = response['data']['holidays_taken'];
          _remainingDays = response['data']['remaining_days'];
          _isLoading = false;
        });
        debugPrint(
          'Fetched: holidaysTaken=$_holidaysTaken, remainingDays=$_remainingDays',
        );
      } else {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildHolidayRow(
    BuildContext context,
    int index,
    DateTime start,
    DateTime end,
    int days, {
    required int leaveId,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Main content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // First row with Holiday number and days together
                  Row(
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Holiday $index: ',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            TextSpan(
                              text: '($days DAYS)',
                              style: GoogleFonts.poppins(
                                color: AppTheme.meaRed,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Second row with date range
                  Text(
                    '${_formatDate(start)} - ${_formatDate(end)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.normal,
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            // Delete button
            SizedBox(
              width: 40,
              child: Center(
                child: IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: AppTheme.meaRed,
                    size: 22,
                  ),
                  onPressed: () => _showDeleteConfirmation(context, leaveId),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  DateTimeRange? _selectedRange;

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Extracted method to handle leave request submission without using BuildContext after async operations
  Future<void> _submitLeaveRequest(BuildContext context) async {
    if (_selectedRange == null) return;

    // Show initial message before any async operations
    showSuccessFlushbar(context, 'Submitting leave request...');

    try {
      // Prepare data for API call
      final startDate = _selectedRange!.start;
      final endDate = _selectedRange!.end;
      final notes = null; // Optionally add notes field
      final apiKey = ApiConstants.apiKey;

      // First async operation - get token
      final jwtToken = await AuthService().getToken();

      // Check if widget is still mounted after first async operation
      if (!mounted) return;

      // Handle null token case
      if (jwtToken == null) {
        _showError('You must be logged in.');
        return;
      }

      // Create service
      final service = AnnualLeavesService(apiKey: apiKey, jwtToken: jwtToken);

      // Second async operation - submit leave request
      final response = await service.submitAnnualLeave(
        startDate: startDate.toIso8601String().split('T')[0],
        endDate: endDate.toIso8601String().split('T')[0],
        notes: notes,
      );

      // Check if widget is still mounted after second async operation
      if (!mounted) return;

      // Handle response without using BuildContext directly
      if (response['success'] == true) {
        _showSuccess('Leave request submitted!');
        setState(() {
          _selectedRange = null;
        });

        // Third async operation - fetch updated leaves
        await _fetchAnnualLeaves();
      } else if (response['success'] == false) {
        _showError(response['message']);
      } else if (response['errors'] != null) {
        final errors = response['errors'] as Map<String, dynamic>;
        final errorMsg = errors.values
            .map((e) => (e as List).join(', '))
            .join('\n');

        _showError(errorMsg);
      } else {
        _showError('Failed to submit leave request.');
      }
    } catch (e) {
      if (!mounted) return;
      _showError('Error: $e');
    }
  }

  // Helper methods to show messages without passing BuildContext across async gaps
  void _showSuccess(String message) {
    if (!mounted) return;
    showSuccessFlushbar(context, message);
  }

  void _showError(String message) {
    if (!mounted) return;
    showErrorFlushbar(context, message);
  }

  // Show confirmation dialog before deleting annual leave
  void _showDeleteConfirmation(BuildContext context, int leaveId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            'Delete Annual Leave',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this annual leave request?',
            style: GoogleFonts.poppins(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'CANCEL',
                style: GoogleFonts.poppins(
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: Text(
                'DELETE',
                style: GoogleFonts.poppins(
                  color: AppTheme.meaRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
                _deleteAnnualLeave(leaveId); // Execute delete operation
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          elevation: 5,
        );
      },
    );
  }

  // Delete annual leave request
  Future<void> _deleteAnnualLeave(int leaveId) async {
    _showSuccess('Processing deletion request...');

    try {
      final apiKey = ApiConstants.apiKey;
      final jwtToken = await AuthService().getToken();

      if (!mounted) return;

      // Handle null token case
      if (jwtToken == null) {
        _showError('You must be logged in.');
        return;
      }

      // Create service
      final service = AnnualLeavesService(apiKey: apiKey, jwtToken: jwtToken);

      // Send delete request
      final response = await service.deleteAnnualLeave(leaveId);

      if (!mounted) return;

      // Handle response
      if (response['success'] == true) {
        _showSuccess('Annual leave deleted successfully');

        // Refresh annual leaves list
        await _fetchAnnualLeaves();
      } else {
        _showError(response['message'] ?? 'Failed to delete annual leave');
      }
    } catch (e) {
      if (!mounted) return;
      _showError('Error: $e');
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _selectedRange,
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Colors.teal, // Customize as needed
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
              ),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() {
        _selectedRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: _pickDateRange,
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey, width: 1),
                    // borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'CHOOSE DATE',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                      Image.asset(
                        'assets/icons/calendar2.png',
                        width: 38,
                        height: 38,
                      ),
                    ],
                  ),
                ),
              ),
              if (_selectedRange != null)
                Padding(
                  padding: const EdgeInsets.only(left: 4.0, top: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_formatDate(_selectedRange!.start)} - ${_formatDate(_selectedRange!.end)}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.black87,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed:
                            _selectedRange == null
                                ? null
                                : () {
                                  // Pass the current context to the method
                                  _submitLeaveRequest(context);
                                },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          backgroundColor: AppTheme.meaGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: Text(
                          'SUBMIT HOLIDAY',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 16),
        Expanded(
          child:
              _isLoading
                  ? ListView.builder(
                    padding: const EdgeInsets.only(
                      top: 16,
                      bottom: 16,
                      left: 16,
                      right: 16,
                    ),
                    itemCount: 3, // 3 shimmer only
                    itemBuilder: (context, idx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          height: 56,
                          width: double.infinity,
                        ),
                      );
                    },
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.only(
                      top: 16,
                      bottom: 150,
                      left: 16,
                      right: 16,
                    ),
                    itemCount: _leaves.length + 2, // holidays + 2 summary
                    itemBuilder: (context, idx) {
                      if (idx < _leaves.length) {
                        final leave = _leaves[idx];
                        final start = DateTime.parse(leave['start_date']);
                        final end = DateTime.parse(leave['end_date']);
                        final days = leave['number_of_days'] ?? 0;
                        final leaveId = leave['id'] as int;
                        return _buildHolidayRow(
                          context,
                          idx + 1,
                          start,
                          end,
                          days,
                          leaveId: leaveId,
                        );
                      } else if (idx == _leaves.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 20, bottom: 16.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Holidays Taken: ${(_holidaysTaken != null && _holidaysTaken!.isNotEmpty) ? _holidaysTaken : '0 DAYS'}',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.normal,
                                color: AppTheme.meaGreen,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      } else {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Remaining: ${(_remainingDays != null && _remainingDays!.isNotEmpty) ? _remainingDays : '0 DAYS'}',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.normal,
                                color: AppTheme.meaGreen,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      }
                    },
                  ),
        ),
      ],
    );
  }
}
