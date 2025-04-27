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
    int days,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Holiday $index:',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_formatDate(start)} - ${_formatDate(end)}',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.normal,
              color: Colors.black87,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '($days DAYS)',
            style: GoogleFonts.poppins(color: AppTheme.meaRed, fontSize: 14),
          ),
        ],
      ),
    );
  }

  DateTimeRange? _selectedRange;

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
                                : () async {
                                  final startDate = _selectedRange!.start;
                                  final endDate = _selectedRange!.end;
                                  final notes =
                                      null; // Optionally add notes field
                                  showSuccessFlushbar(
                                    context,
                                    'Submitting leave request...',
                                  );
                                  try {
                                    final apiKey = ApiConstants.apiKey;
                                    final jwtToken =
                                        await AuthService().getToken();
                                    if (jwtToken == null) {
                                      showErrorFlushbar(
                                        context,
                                        'You must be logged in.',
                                      );
                                      return;
                                    }
                                    final service = AnnualLeavesService(
                                      apiKey: apiKey,
                                      jwtToken: jwtToken,
                                    );
                                    final response = await service
                                        .submitAnnualLeave(
                                          startDate:
                                              startDate.toIso8601String().split(
                                                'T',
                                              )[0],
                                          endDate:
                                              endDate.toIso8601String().split(
                                                'T',
                                              )[0],
                                          notes: notes,
                                        );
                                    if (response['success'] == true) {
                                      showSuccessFlushbar(
                                        context,
                                        'Leave request submitted!',
                                      );
                                      setState(() {
                                        _selectedRange = null;
                                      });
                                      await _fetchAnnualLeaves();
                                    } else if (response['errors'] != null) {
                                      final errors =
                                          response['errors']
                                              as Map<String, dynamic>;
                                      final errorMsg = errors.values
                                          .map((e) => (e as List).join(', '))
                                          .join('\n');
                                      showErrorFlushbar(context, errorMsg);
                                    } else {
                                      showErrorFlushbar(
                                        context,
                                        'Failed to submit leave request.',
                                      );
                                    }
                                  } catch (e) {
                                    showErrorFlushbar(context, 'Error: $e');
                                  }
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
          child: _isLoading
              ? ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  itemCount: 5 + 2, // 5 shimmer + 2 summary
                  itemBuilder: (context, idx) {
                    if (idx < 5) {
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
                    } else if (idx == 5) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Center(
                          child: Text(
                            'Holidays Taken: ${(_holidaysTaken != null && _holidaysTaken!.isNotEmpty) ? _holidaysTaken : '0 DAYS'}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.meaGreen,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    } else {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Center(
                          child: Text(
                            'Remaining: ${(_remainingDays != null && _remainingDays!.isNotEmpty) ? _remainingDays : '0 DAYS'}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.meaGreen,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  itemCount: _leaves.length + 2, // holidays + 2 summary
                  itemBuilder: (context, idx) {
                    if (idx < _leaves.length) {
                      final leave = _leaves[idx];
                      final start = DateTime.parse(leave['start_date']);
                      final end = DateTime.parse(leave['end_date']);
                      final days = leave['number_of_days'] ?? 0;
                      return _buildHolidayRow(context, idx + 1, start, end, days);
                    } else if (idx == _leaves.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Center(
                          child: Text(
                            'Holidays Taken: ${(_holidaysTaken != null && _holidaysTaken!.isNotEmpty) ? _holidaysTaken : '0 DAYS'}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.meaGreen,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    } else {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Center(
                          child: Text(
                            'Remaining: ${(_remainingDays != null && _remainingDays!.isNotEmpty) ? _remainingDays : '0 DAYS'}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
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
