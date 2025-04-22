import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:url_launcher/url_launcher.dart';

class InsuranceScreen extends StatelessWidget {
  const InsuranceScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const InsuranceContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'INSURANCE',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class Insurance {
  final int id;
  final String name;
  final String phoneNumber;

  Insurance({required this.id, required this.name, required this.phoneNumber});

  factory Insurance.fromJson(Map<String, dynamic> json) {
    return Insurance(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phone_number'],
    );
  }
}

class InsuranceContent extends StatefulWidget {
  const InsuranceContent({super.key});

  @override
  State<InsuranceContent> createState() => _InsuranceContentState();
}

class _InsuranceContentState extends State<InsuranceContent> {
  final ApiService _apiService = ApiService();
  List<Insurance> _insurances = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchInsurances();
  }

  Future<void> _fetchInsurances() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _apiService.get('/api/insurances');

      // Check if widget is still mounted before updating state
      if (!mounted) return;

      if (data != null && data['success'] == true && data['data'] != null) {
        final List<dynamic> insurancesJson = data['data'];
        setState(() {
          _insurances =
              insurancesJson.map((json) => Insurance.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              data != null && data['message'] != null
                  ? data['message']
                  : 'No insurances found';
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

  void _callInsurance(String phoneNumber) async {
    final Uri phoneUri = Uri.parse('tel:$phoneNumber');
    if (!await launchUrl(phoneUri)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not call $phoneNumber')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: RefreshIndicator(
        onRefresh: _fetchInsurances,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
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

    if (_insurances.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'No insurance providers found.',
            style: GoogleFonts.poppins(fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          // Table header
          Container(
            width: double.infinity,
            color: AppTheme.meaBlue,
            padding: const EdgeInsets.symmetric(
              vertical: 12.0,
              horizontal: 16.0,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'INSURANCE COMPANY',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'HOTLINE',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),

          // Table rows
          for (var insurance in _insurances)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.0),
              child: _buildInsuranceRow(insurance),
            ),

          // Bottom padding
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildInsuranceRow(Insurance insurance) {
    return InkWell(
      onTap: () => _callInsurance(insurance.phoneNumber),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFFEDEDED)),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                insurance.name.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                insurance.phoneNumber,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
