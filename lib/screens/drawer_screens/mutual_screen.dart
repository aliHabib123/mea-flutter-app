import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:url_launcher/url_launcher.dart';

class MutualScreen extends StatelessWidget {
  const MutualScreen({super.key});
  
  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const MutualContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'MUTUAL',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class MutualItem {
  final String name;
  final String staffNo;
  final String title;
  final String date;
  final String time;
  final String flightNo;
  final String description;

  MutualItem({
    required this.name,
    required this.staffNo,
    required this.title,
    required this.date,
    required this.time,
    required this.flightNo,
    required this.description,
  });
}

class MutualContent extends StatefulWidget {
  const MutualContent({super.key});

  @override
  State<MutualContent> createState() => _MutualContentState();
}

class _MutualContentState extends State<MutualContent> {
  // Hardcoded data for now
  final List<MutualItem> _mutualItems = [
    MutualItem(
      name: 'RAMI RIHANY',
      staffNo: '6780',
      title: 'PILOT',
      date: '25-2-28',
      time: '10:00 AM',
      flightNo: 'MEA6780',
      description: 'AM SHIFT',
    ),
    MutualItem(
      name: 'RAMI RIHANY',
      staffNo: '6780',
      title: 'PILOT',
      date: '25-2-28',
      time: '10:00 AM',
      flightNo: 'MEA6780',
      description: 'AM SHIFT',
    ),
    MutualItem(
      name: 'RAMI RIHANY',
      staffNo: '6780',
      title: 'PILOT',
      date: '25-2-28',
      time: '10:00 AM',
      flightNo: 'MEA6780',
      description: 'AM SHIFT',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // List of mutual items
            for (int i = 0; i < _mutualItems.length; i++)
              _buildMutualCard(i + 1, _mutualItems[i]),
            
            // Bottom padding
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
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
                _buildInfoRow('TITLE', item.title),
                const SizedBox(height: 8),
                
                // Date row
                _buildInfoRow('DATE', item.date),
                const SizedBox(height: 8),
                
                // Time row
                _buildInfoRow('TIME', item.time),
                const SizedBox(height: 8),
                
                // Flight No row
                _buildInfoRow('FLIGHT NO.', item.flightNo),
                const SizedBox(height: 8),
                
                // Description row
                _buildInfoRow('DESCRIPTION', item.description),
                const SizedBox(height: 16),
                
                // Contact button - aligned to the left
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: () {
                      _launchWhatsApp('971527237615');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    child: Text(
                      'CONTACT',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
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
  
  // Function to launch WhatsApp with the given phone number
  void _launchWhatsApp(String phoneNumber) async {
    final Uri whatsappUrl = Uri.parse('https://wa.me/$phoneNumber');
    if (!await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch WhatsApp')),
      );
    }
  }
}
