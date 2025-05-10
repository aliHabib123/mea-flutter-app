import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/complaint/complaint_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';
import 'package:mea_mobile/widgets/keyboard_actions_text_field.dart';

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
  final FocusNode _complaintFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();
  String? _selectedTitle;

  final List<String> _titleOptions = [
    'General',
    'Service',
    'Flight',
    'Staff',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _complaintController.dispose();
    _complaintFocusNode.dispose();
    _mobileFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    if (_formKey.currentState!.validate() && _selectedTitle != null) {
      // Show loading indicator
      _showLoadingIndicator();

      try {
        // Create complaint service instance
        final complaintService = ComplaintService();

        // Call API to submit complaint
        final response = await complaintService.submitComplaint(
          name: _nameController.text.trim(),
          title: _selectedTitle!,
          email: _emailController.text.trim(),
          mobile: _mobileController.text.trim(),
          complaint: _complaintController.text.trim(),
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
          _nameController.clear();
          _emailController.clear();
          _mobileController.clear();
          _complaintController.clear();
          setState(() {
            _selectedTitle = null;
          });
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
    } else if (_selectedTitle == null) {
      // Show error for title dropdown without async gap
      _showError('Please select a complaint title');
      setState(() {}); // Trigger rebuild to show error
    }
  }

  // Helper method to show loading indicator
  void _showLoadingIndicator() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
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

  void _showTitleDropdown(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.5,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(51),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title and close button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Title',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.meaRed,
                            width: 1.0,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppTheme.meaRed,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Divider
              Container(height: 1, color: Colors.black.withAlpha(25)),

              // Items list
              Expanded(
                child: ListView.builder(
                  itemCount: _titleOptions.length,
                  itemBuilder: (context, index) {
                    final item = _titleOptions[index];
                    final isSelected = _selectedTitle == item;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedTitle = item;
                        });
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.black.withAlpha(25),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color:
                                    isSelected
                                        ? AppTheme.meaRed
                                        : Colors.black87,
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check,
                                color: AppTheme.meaRed,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardActionsForm(
      actions: [
        KeyboardActionsForm.doneButton(
          _mobileFocusNode,
          doneButtonColor: Colors.blue,
        ),
        KeyboardActionsForm.doneButton(
          _complaintFocusNode,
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
                padding: const EdgeInsets.all(16.0),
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
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Title dropdown (half width)
                        Expanded(
                          child: InkWell(
                            onTap: () => _showTitleDropdown(context),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Title',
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
                                errorText:
                                    _formKey.currentState?.validate() ==
                                                false &&
                                            _selectedTitle == null
                                        ? 'Please select a title'
                                        : null,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedTitle ?? 'Select',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color:
                                          _selectedTitle != null
                                              ? Colors.black
                                              : Colors.black54,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),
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
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    // Mobile field
                    TextFormField(
                      controller: _mobileController,
                      focusNode: _mobileFocusNode,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Mobile',
                        labelStyle: GoogleFonts.poppins(fontSize: 14),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),

                    // Complaint field - using our reusable component
                    TextFormField(
                      controller: _complaintController,
                      focusNode: _complaintFocusNode,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Complaint',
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
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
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
                    const SizedBox(height: 140),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
