import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class ComplaintScreen extends StatelessWidget {
  const ComplaintScreen({super.key});
  
  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const ComplaintContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'COMPLAINT',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {},
      child: getContent(),
    );
  }
}

class ComplaintContent extends StatefulWidget {
  const ComplaintContent({super.key});

  @override
  State<ComplaintContent> createState() => _ComplaintContentState();
}

class _ComplaintContentState extends State<ComplaintContent> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _complaintController = TextEditingController();
  String? _selectedTitle;

  final List<String> _titleOptions = [
    'General',
    'Service',
    'Flight',
    'Staff',
    'Other'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _complaintController.dispose();
    super.dispose();
  }

  void _submitComplaint() {
    if (_formKey.currentState!.validate()) {
      // TODO: Implement API call to submit complaint
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complaint submitted successfully')),
      );
      
      // Clear form
      _nameController.clear();
      _emailController.clear();
      _mobileController.clear();
      _complaintController.clear();
      setState(() {
        _selectedTitle = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                  const SizedBox(height: 8),
                  Text(
                    'Do you have\na complaint?',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Form fields section with padding
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Name and Title fields in a row
                  Row(
                    children: [
                      // Name field (half width)
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          style: GoogleFonts.poppins(fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Name',
                            labelStyle: GoogleFonts.poppins(fontSize: 14),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            prefixText: '*',
                            prefixStyle: const TextStyle(color: Colors.red),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Title dropdown (half width)
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          style: GoogleFonts.poppins(fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Title',
                            labelStyle: GoogleFonts.poppins(fontSize: 14),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            prefixText: '*',
                            prefixStyle: const TextStyle(color: Colors.red),
                          ),
                          value: _selectedTitle,
                          hint: const Text('Select'),
                          items: _titleOptions.map((String title) {
                            return DropdownMenuItem<String>(
                              value: title,
                              child: Text(title),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedTitle = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a title';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Email field
                  TextFormField(
                    controller: _emailController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: GoogleFonts.poppins(fontSize: 14),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  
                  // Mobile field
                  TextFormField(
                    controller: _mobileController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Mobile',
                      labelStyle: GoogleFonts.poppins(fontSize: 14),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  
                  // Complaint field
                  TextFormField(
                    controller: _complaintController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Complaint',
                      labelStyle: GoogleFonts.poppins(fontSize: 14),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      prefixText: '*',
                      prefixStyle: const TextStyle(color: Colors.red),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your complaint';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  // Submit button
                  ElevatedButton(
                    onPressed: _submitComplaint,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: const Text('SUBMIT COMPLAINT'),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
