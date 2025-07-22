import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/services/syndicate/syndicate_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/error_message.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/success_message.dart';
import 'package:signature/signature.dart';
import 'package:path_provider/path_provider.dart';

class SyndicateRegistrationScreen extends StatefulWidget {
  const SyndicateRegistrationScreen({super.key});

  @override
  State<SyndicateRegistrationScreen> createState() =>
      _SyndicateRegistrationScreenState();
}

class _SyndicateRegistrationScreenState
    extends State<SyndicateRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _registrationSuccess = false;
  final _scrollController = ScrollController();

  // Form controllers for main user
  final _employmentNumberController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _spouseNameController = TextEditingController();
  final _employmentDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _syndicateMembershipNumberController = TextEditingController();
  final _dateOfMembershipController = TextEditingController();

  // Dropdown values
  String? _selectedBloodType;
  String? _selectedMaritalStatus;

  // Children list
  final List<Child> _children = [];

  // Validation errors
  Map<String, bool> _hasError = {};
  Map<String, List<String>>? _validationErrors;

  // Signature controller
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Signature data
  Uint8List? _signatureImage;
  bool _hasSignature = false;

  @override
  void dispose() {
    _employmentNumberController.dispose();
    _firstNameController.dispose();
    _fatherNameController.dispose();
    _familyNameController.dispose();
    _dateOfBirthController.dispose();
    _spouseNameController.dispose();
    _employmentDateController.dispose();
    _addressController.dispose();
    _areaController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    _phoneNumberController.dispose();
    _syndicateMembershipNumberController.dispose();
    _dateOfMembershipController.dispose();
    _scrollController.dispose();
    _signatureController.dispose();
    super.dispose();
  }
  
  // Clear the signature
  void _clearSignature() {
    setState(() {
      _signatureController.clear();
      _signatureImage = null;
      _hasSignature = false;
    });
  }
  
  // Show signature dialog
  Future<void> _showSignatureDialog() async {
    // Reset signature state
    _clearSignature();
    
    // Show dialog with signature pad
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: EdgeInsets.zero, // Remove default dialog margins
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: Colors.white,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              final dialogWidth = screenWidth * 0.98; // 98% of screen width
              final maxDialogWidth = 600.0;
              return Container(
                width: screenWidth < 700 ? dialogWidth : maxDialogWidth,
                padding: const EdgeInsets.only(top: 16, bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'YOUR SIGNATURE',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Please sign in the box below.',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 300,
                      width: double.infinity, // This will fill the dialog
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.zero,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.zero,
                        child: Signature(
                          controller: _signatureController,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _signatureController.clear(),
                      icon: const Icon(Icons.clear, color: Colors.red),
                      label: const Text(
                        'CLEAR',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(
                            'CANCEL',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_signatureController.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please provide a signature'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            Navigator.of(context).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.meaRed,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            'SAVE SIGNATURE',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
    
    // If user confirmed with a signature, process it
    if (result == true) {
      // Process the signature after dialog is closed
      final signature = await _signatureController.toPngBytes();
      
      // Check if still mounted after async operation
      if (!mounted) return;
      
      setState(() {
        _signatureImage = signature;
        _hasSignature = true;
        _hasError['signature'] = false;
      });
      
      debugPrint('Signature saved: ${_signatureImage?.length} bytes');
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.meaRed,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  bool _validateForm() {
    setState(() {
      _hasError = {};
    });

    bool isValid = true;

    // Validate required fields
    // Employment number is optional
    // Full address is required
    if (_addressController.text.isEmpty) {
      _hasError['address'] = true;
      isValid = false;
    }

    if (_firstNameController.text.isEmpty) {
      _hasError['first_name'] = true;
      isValid = false;
    }

    if (_fatherNameController.text.isEmpty) {
      _hasError['father_name'] = true;
      isValid = false;
    }

    if (_familyNameController.text.isEmpty) {
      _hasError['family_name'] = true;
      isValid = false;
    }

    if (_dateOfBirthController.text.isEmpty) {
      _hasError['date_of_birth'] = true;
      isValid = false;
    }

    if (_selectedMaritalStatus == null) {
      _hasError['marital_status'] = true;
      isValid = false;
    }
    
    // Validate signature
    if (!_hasSignature || _signatureImage == null) {
      _hasError['signature'] = true;
      isValid = false;
    }

    // Spouse name is required only if marital status is married
    if (_selectedMaritalStatus == 'married' &&
        _spouseNameController.text.isEmpty) {
      _hasError['spouse_name'] = true;
      isValid = false;
    }

    // Employment date is optional - no validation needed

    if (_selectedBloodType == null) {
      _hasError['blood_type'] = true;
      isValid = false;
    }

    if (_phoneNumberController.text.isEmpty) {
      _hasError['phone_number'] = true;
      isValid = false;
    }

    // Validate children
    for (int i = 0; i < _children.length; i++) {
      if (_children[i].name.isEmpty) {
        _hasError['child_${i}_name'] = true;
        isValid = false;
      }
      if (_children[i].dateOfBirth.isEmpty) {
        _hasError['child_${i}_date_of_birth'] = true;
        isValid = false;
      }
    }

    return isValid;
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) {
      // Scroll to the top to show validation errors
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return;
    }

    // Show loading dialog
    LoadingDialog.show(context, message: 'Processing your registration...');

    try {
      // Prepare children data
      List<Map<String, String>> childrenData =
          _children.map((child) {
            return {'name': child.name, 'date_of_birth': child.dateOfBirth};
          }).toList();

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        'employment_number': _employmentNumberController.text,
        'first_name': _firstNameController.text,
        'father_name': _fatherNameController.text,
        'family_name': _familyNameController.text,
        'date_of_birth': _dateOfBirthController.text,
        'marital_status': _selectedMaritalStatus!,
        'employment_date': _employmentDateController.text,
        'blood_type': _selectedBloodType!,
        'address': _addressController.text,
        'area': _areaController.text,
        'street': _streetController.text,
        'building': _buildingController.text,
        'phone_number': _phoneNumberController.text,
        'children': childrenData,
      };

      // Add spouse name if marital status is married
      if (_selectedMaritalStatus == 'married') {
        requestBody['spouse_name'] = _spouseNameController.text;
      }

      // Add syndicate membership fields if provided
      if (_syndicateMembershipNumberController.text.isNotEmpty) {
        requestBody['syndicate_membership_number'] =
            _syndicateMembershipNumberController.text;
      }

      if (_dateOfMembershipController.text.isNotEmpty) {
        requestBody['date_of_membership'] = _dateOfMembershipController.text;
      }

      // Use the syndicate service to make the API request with multipart form for signature
      try {
        final syndicateService = SyndicateService();
        
        // If we have a signature, create a temp file and submit as multipart
        if (_hasSignature && _signatureImage != null) {
          // Create temp file for signature
          final tempDir = await getTemporaryDirectory();
          final signatureFile = File('${tempDir.path}/signature.png');
          await signatureFile.writeAsBytes(_signatureImage!);
          
          // Submit with signature file
          await syndicateService.registerSyndicateWithSignature(requestBody, signatureFile);
        } else {
          // Submit without signature
          await syndicateService.registerSyndicate(requestBody);
        }
        
        // Check if widget is still mounted before proceeding
        if (!mounted) return;

        // Hide loading dialog
        Navigator.pop(context);

        // Set success state to show success message and hide form
        setState(() {
          _registrationSuccess = true;
        });
      } catch (e) {
        // Check if widget is still mounted before proceeding
        if (!mounted) return;

        // Hide loading dialog
        Navigator.pop(context);

        // Handle error response
        if (e is ApiException) {
          if (e.statusCode == 422 &&
              e.data != null &&
              e.data['errors'] != null) {
            setState(() {
              _validationErrors = Map<String, List<String>>.from(
                e.data['errors'].map(
                  (key, value) => MapEntry(key, List<String>.from(value)),
                ),
              );
            });
          } else {
            // Check if widget is still mounted before proceeding
            if (mounted) {
              ErrorMessage.show(context, message: e.message);
            }
          }
        } else {
          // Check if widget is still mounted before proceeding
          if (mounted) {
            ErrorMessage.show(
              context,
              message: 'Registration failed. Please try again.',
            );
          }
        }
      }
    } catch (e) {
      // Check if widget is still mounted before proceeding
      if (!mounted) return;

      // Hide loading dialog
      Navigator.pop(context);

      // Check if widget is still mounted before proceeding
      if (mounted) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _addChild() {
    setState(() {
      _children.add(Child(name: '', dateOfBirth: ''));
    });
  }

  void _removeChild(int index) {
    setState(() {
      _children.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Syndicate Registration',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body:
          _registrationSuccess
              ? Center(
                child: SuccessMessage(
                  title: 'Registration Successful',
                  message:
                      'Your syndicate registration has been submitted successfully. We will review your application and get back to you soon.',
                  icon: Icons.check_circle_outline,
                  actionText: 'Back to Home',
                  onAction: () {
                    Navigator.pop(context);
                  },
                ),
              )
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Center(
                          child: Column(
                            children: [
                              Text(
                                'Syndicate Registration Form',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.meaRed,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please fill in your information',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Display validation errors if any
                        if (_validationErrors != null &&
                            _validationErrors!.isNotEmpty)
                          ValidationErrorDisplay(
                            errors: _validationErrors!,
                            onDismiss: () {
                              setState(() {
                                _validationErrors = null;
                              });
                            },
                          ),

                        // Form
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Personal Information Section
                            _buildSectionHeader('Personal Information'),

                            // Employment Number (optional)
                            _buildTextField(
                              controller: _employmentNumberController,
                              label: 'Employment Number',
                              isRequired: false, // Optional field
                              errorKey: 'employment_number',
                            ),

                            const SizedBox(height: 12),

                            // First Name
                            _buildTextField(
                              controller: _firstNameController,
                              label: 'First Name',
                              isRequired: true,
                              errorKey: 'first_name',
                            ),

                            const SizedBox(height: 12),

                            // Father Name
                            _buildTextField(
                              controller: _fatherNameController,
                              label: 'Father Name',
                              isRequired: true,
                              errorKey: 'father_name',
                            ),

                            const SizedBox(height: 12),

                            // Family Name
                            _buildTextField(
                              controller: _familyNameController,
                              label: 'Family Name',
                              isRequired: true,
                              errorKey: 'family_name',
                            ),

                            const SizedBox(height: 12),

                            // Date of Birth and Blood Type
                            Row(
                              children: [
                                // Date of Birth
                                Expanded(
                                  child: _buildDateField(
                                    controller: _dateOfBirthController,
                                    label: 'Date of Birth',
                                    isRequired: true,
                                    errorKey: 'date_of_birth',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Blood Type dropdown
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withAlpha(30),
                                      borderRadius: BorderRadius.zero,
                                      border:
                                          _hasError['blood_type'] == true
                                              ? Border.all(
                                                color: Colors.red,
                                                width: 1.0,
                                              )
                                              : Border.all(
                                                color: Colors.grey.withAlpha(
                                                  80,
                                                ),
                                                width: 1.0,
                                              ),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        // Show bottom sheet for blood type selection
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: Colors.transparent,
                                          isScrollControlled: true,
                                          builder: (context) {
                                            final bloodTypes = [
                                              {
                                                'display': 'A Positive',
                                                'value': 'A+',
                                              },
                                              {
                                                'display': 'A Negative',
                                                'value': 'A-',
                                              },
                                              {
                                                'display': 'B Positive',
                                                'value': 'B+',
                                              },
                                              {
                                                'display': 'B Negative',
                                                'value': 'B-',
                                              },
                                              {
                                                'display': 'AB Positive',
                                                'value': 'AB+',
                                              },
                                              {
                                                'display': 'AB Negative',
                                                'value': 'AB-',
                                              },
                                              {
                                                'display': 'O Positive',
                                                'value': 'O+',
                                              },
                                              {
                                                'display': 'O Negative',
                                                'value': 'O-',
                                              },
                                            ];

                                            return Container(
                                              height:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.height *
                                                  0.7,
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
                                                    margin:
                                                        const EdgeInsets.only(
                                                          top: 10,
                                                        ),
                                                    width: 40,
                                                    height: 4,
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withAlpha(51),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            2,
                                                          ),
                                                    ),
                                                  ),

                                                  // Title and close button
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.fromLTRB(
                                                          16,
                                                          16,
                                                          16,
                                                          16,
                                                        ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Select Blood Type',
                                                          style:
                                                              GoogleFonts.poppins(
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap:
                                                              () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                  ),
                                                          child: Container(
                                                            width: 36,
                                                            height: 36,
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  Colors
                                                                      .transparent,
                                                              shape:
                                                                  BoxShape
                                                                      .circle,
                                                              border: Border.all(
                                                                color:
                                                                    AppTheme
                                                                        .meaRed,
                                                                width: 1.0,
                                                              ),
                                                            ),
                                                            child: const Icon(
                                                              Icons.close,
                                                              color:
                                                                  AppTheme
                                                                      .meaRed,
                                                              size: 20,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // List of options
                                                  Expanded(
                                                    child: ListView.builder(
                                                      itemCount:
                                                          bloodTypes.length,
                                                      itemBuilder: (
                                                        context,
                                                        index,
                                                      ) {
                                                        final item =
                                                            bloodTypes[index];
                                                        final bool isSelected =
                                                            _selectedBloodType ==
                                                            item['value'];

                                                        return InkWell(
                                                          onTap: () {
                                                            setState(() {
                                                              _selectedBloodType =
                                                                  item['value'];
                                                              _hasError['blood_type'] =
                                                                  false;
                                                            });
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16,
                                                                  vertical: 12,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  isSelected
                                                                      ? AppTheme
                                                                          .meaRedOpacity90
                                                                      : Colors
                                                                          .transparent,
                                                              border: Border(
                                                                bottom: BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .withValues(
                                                                        red:
                                                                            158,
                                                                        green:
                                                                            158,
                                                                        blue:
                                                                            158,
                                                                        alpha:
                                                                            76,
                                                                      ),
                                                                  width: 1,
                                                                ),
                                                              ),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    item['display']!,
                                                                    style: GoogleFonts.poppins(
                                                                      fontSize:
                                                                          16,
                                                                      color:
                                                                          Colors
                                                                              .black87,
                                                                      fontWeight:
                                                                          isSelected
                                                                              ? FontWeight.w600
                                                                              : FontWeight.normal,
                                                                    ),
                                                                  ),
                                                                ),
                                                                if (isSelected)
                                                                  const Icon(
                                                                    Icons.check,
                                                                    color:
                                                                        AppTheme
                                                                            .meaRed,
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
                                      },
                                      child: TextFormField(
                                        readOnly: true,
                                        enabled: false,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'Blood Type *',
                                          labelStyle: GoogleFonts.poppins(
                                            color: Colors.black54,
                                            fontSize: 14,
                                          ),
                                          border: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 5,
                                              ),
                                          suffixIcon: const Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.black54,
                                          ),
                                          errorStyle: const TextStyle(
                                            height: 0,
                                          ),
                                        ),
                                        controller: TextEditingController(
                                          text:
                                              _selectedBloodType != null
                                                  ? {
                                                    'A+': 'A Positive',
                                                    'A-': 'A Negative',
                                                    'B+': 'B Positive',
                                                    'B-': 'B Negative',
                                                    'AB+': 'AB Positive',
                                                    'AB-': 'AB Negative',
                                                    'O+': 'O Positive',
                                                    'O-': 'O Negative',
                                                  }[_selectedBloodType]
                                                  : '',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Marital Status and Spouse Name
                            Row(
                              children: [
                                // Marital Status dropdown
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withAlpha(30),
                                      borderRadius: BorderRadius.zero,
                                      border:
                                          _hasError['marital_status'] == true
                                              ? Border.all(
                                                color: Colors.red,
                                                width: 1.0,
                                              )
                                              : Border.all(
                                                color: Colors.grey.withAlpha(
                                                  80,
                                                ),
                                                width: 1.0,
                                              ),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        // Show bottom sheet for marital status selection
                                        showModalBottomSheet(
                                          context: context,
                                          backgroundColor: Colors.transparent,
                                          isScrollControlled: true,
                                          builder: (context) {
                                            final maritalStatuses = [
                                              {
                                                'display': 'Single',
                                                'value': 'single',
                                              },
                                              {
                                                'display': 'Married',
                                                'value': 'married',
                                              },
                                              {
                                                'display': 'Divorced',
                                                'value': 'divorced',
                                              },
                                              {
                                                'display': 'Widowed',
                                                'value': 'widowed',
                                              },
                                            ];

                                            return Container(
                                              height:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.height *
                                                  0.7,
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
                                                    margin:
                                                        const EdgeInsets.only(
                                                          top: 10,
                                                        ),
                                                    width: 40,
                                                    height: 4,
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withAlpha(51),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            2,
                                                          ),
                                                    ),
                                                  ),

                                                  // Title and close button
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.fromLTRB(
                                                          16,
                                                          16,
                                                          16,
                                                          16,
                                                        ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Select Marital Status',
                                                          style:
                                                              GoogleFonts.poppins(
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                        ),
                                                        GestureDetector(
                                                          onTap:
                                                              () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                  ),
                                                          child: Container(
                                                            width: 36,
                                                            height: 36,
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  Colors
                                                                      .transparent,
                                                              shape:
                                                                  BoxShape
                                                                      .circle,
                                                              border: Border.all(
                                                                color:
                                                                    AppTheme
                                                                        .meaRed,
                                                                width: 1.0,
                                                              ),
                                                            ),
                                                            child: const Icon(
                                                              Icons.close,
                                                              color:
                                                                  AppTheme
                                                                      .meaRed,
                                                              size: 20,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // List of options
                                                  Expanded(
                                                    child: ListView.builder(
                                                      itemCount:
                                                          maritalStatuses
                                                              .length,
                                                      itemBuilder: (
                                                        context,
                                                        index,
                                                      ) {
                                                        final item =
                                                            maritalStatuses[index];
                                                        final bool isSelected =
                                                            _selectedMaritalStatus ==
                                                            item['value'];

                                                        return InkWell(
                                                          onTap: () {
                                                            setState(() {
                                                              _selectedMaritalStatus =
                                                                  item['value'];
                                                              _hasError['marital_status'] =
                                                                  false;
                                                            });
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16,
                                                                  vertical: 12,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  isSelected
                                                                      ? AppTheme
                                                                          .meaRedOpacity10
                                                                      : Colors
                                                                          .transparent,
                                                              border: Border(
                                                                bottom: BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .withValues(
                                                                        red:
                                                                            158,
                                                                        green:
                                                                            158,
                                                                        blue:
                                                                            158,
                                                                        alpha:
                                                                            30,
                                                                      ),
                                                                  width: 1,
                                                                ),
                                                              ),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    item['display']!,
                                                                    style: GoogleFonts.poppins(
                                                                      fontSize:
                                                                          16,
                                                                      color:
                                                                          Colors
                                                                              .black87,
                                                                      fontWeight:
                                                                          isSelected
                                                                              ? FontWeight.w600
                                                                              : FontWeight.normal,
                                                                    ),
                                                                  ),
                                                                ),
                                                                if (isSelected)
                                                                  const Icon(
                                                                    Icons.check,
                                                                    color:
                                                                        AppTheme
                                                                            .meaRed,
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
                                      },
                                      child: TextFormField(
                                        readOnly: true,
                                        enabled: false,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'Marital Status *',
                                          labelStyle: GoogleFonts.poppins(
                                            color: Colors.black54,
                                            fontSize: 14,
                                          ),
                                          border: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 5,
                                              ),
                                          suffixIcon: const Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.black54,
                                          ),
                                          errorStyle: const TextStyle(
                                            height: 0,
                                          ),
                                        ),
                                        controller: TextEditingController(
                                          text:
                                              _selectedMaritalStatus != null
                                                  ? {
                                                    'single': 'Single',
                                                    'married': 'Married',
                                                    'divorced': 'Divorced',
                                                    'widowed': 'Widowed',
                                                  }[_selectedMaritalStatus]
                                                  : '',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Spouse Name (only visible if married)
                                Expanded(
                                  child:
                                      _selectedMaritalStatus == 'married'
                                          ? _buildTextField(
                                            controller: _spouseNameController,
                                            label: 'Spouse Name',
                                            isRequired: true,
                                            errorKey: 'spouse_name',
                                          )
                                          : Container(),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Employment Date (optional)
                            _buildDateField(
                              controller: _employmentDateController,
                              label: 'Employment Date',
                              isRequired: false, // Optional field
                              errorKey: 'employment_date',
                            ),

                            const SizedBox(height: 24),

                            // Contact Information Section
                            _buildSectionHeader('Contact Information'),

                            // Phone Number
                            _buildTextField(
                              controller: _phoneNumberController,
                              label: 'Phone Number',
                              isRequired: true,
                              errorKey: 'phone_number',
                              keyboardType: TextInputType.phone,
                            ),

                            const SizedBox(height: 12),

                            // Address (required)
                            _buildTextField(
                              controller: _addressController,
                              label: 'Full Address',
                              isRequired: true, // Required field
                              errorKey: 'address',
                            ),

                            const SizedBox(height: 12),

                            // Area
                            _buildTextField(
                              controller: _areaController,
                              label: 'Area',
                              isRequired: false,
                              errorKey: 'area',
                            ),

                            const SizedBox(height: 12),

                            // Street
                            _buildTextField(
                              controller: _streetController,
                              label: 'Street',
                              isRequired: false,
                              errorKey: 'street',
                            ),

                            const SizedBox(height: 12),

                            // Building
                            _buildTextField(
                              controller: _buildingController,
                              label: 'Building',
                              isRequired: false,
                              errorKey: 'building',
                            ),

                            const SizedBox(height: 24),

                            // Syndicate Information Section
                            _buildSectionHeader(
                              'Syndicate Information (Optional)',
                            ),

                            // Syndicate Membership Number
                            _buildTextField(
                              controller: _syndicateMembershipNumberController,
                              label: 'Syndicate Membership Number',
                              isRequired: false,
                              errorKey: 'syndicate_membership_number',
                            ),

                            const SizedBox(height: 12),

                            // Date of Membership
                            _buildDateField(
                              controller: _dateOfMembershipController,
                              label: 'Date of Membership',
                              isRequired: false,
                              errorKey: 'date_of_membership',
                            ),

                            const SizedBox(height: 24),

                            // Children Section
                            _buildSectionHeader('Children Information'),

                            // Children List
                            ..._buildChildrenFields(),

                            // Add Child Button
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: _addChild,
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  'Add Child',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.meaBlue,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),
                            
                            // Signature Section
                            _buildSectionHeader('Signature'),
                            
                            // Signature field
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.grey.withAlpha(30),
                                borderRadius: BorderRadius.zero,
                                border: _hasError['signature'] == true
                                  ? Border.all(color: Colors.red, width: 1.0)
                                  : Border.all(color: Colors.grey.withAlpha(80), width: 1.0),
                              ),
                              child: InkWell(
                                onTap: _showSignatureDialog,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Your Signature *',
                                            style: GoogleFonts.poppins(
                                              color: Colors.black54,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Icon(
                                            _hasSignature ? Icons.check_circle : Icons.edit,
                                            color: _hasSignature ? Colors.green : Colors.grey,
                                            size: 24,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if (_hasSignature)
                                        Container(
                                          height: 100,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(color: Colors.grey.shade300),
                                          ),
                                          child: _signatureImage != null
                                            ? Image.memory(_signatureImage!)
                                            : const Center(child: Text('Signature captured')),
                                        )
                                      else
                                        Container(
                                          height: 60,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(color: Colors.grey.shade300),
                                          ),
                                          child: Center(
                                            child: Text(
                                              'Tap here to sign',
                                              style: GoogleFonts.poppins(
                                                color: Colors.grey,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (_hasError['signature'] == true)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(
                                            'Signature is required',
                                            style: GoogleFonts.poppins(
                                              color: Colors.red,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Submit Button
                            Center(
                              child: ElevatedButton(
                                onPressed: _submitForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.meaRed,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 40),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                                child: Text(
                                  'SUBMIT REGISTRATION',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.meaBlue,
          ),
        ),
        const Divider(color: Colors.grey),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    required String errorKey,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(30),
        borderRadius: BorderRadius.zero,
        border:
            _hasError[errorKey] == true
                ? Border.all(color: Colors.red, width: 1.0)
                : Border.all(color: Colors.grey.withAlpha(80), width: 1.0),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          labelStyle: GoogleFonts.poppins(color: Colors.black54, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),
          errorStyle: const TextStyle(height: 0),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            setState(() {
              _hasError[errorKey] = true;
            });
            return '';
          }
          setState(() {
            _hasError[errorKey] = false;
          });
          return null;
        },
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    required String errorKey,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(30),
        borderRadius: BorderRadius.zero,
        border:
            _hasError[errorKey] == true
                ? Border.all(color: Colors.red, width: 1.0)
                : Border.all(color: Colors.grey.withAlpha(80), width: 1.0),
      ),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 13),
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          labelStyle: GoogleFonts.poppins(color: Colors.black54, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          suffixIcon: Icon(Icons.calendar_today, color: Colors.black54),
          errorStyle: const TextStyle(height: 0),
        ),
        onTap: () => _selectDate(context, controller),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            setState(() {
              _hasError[errorKey] = true;
            });
            return '';
          }
          setState(() {
            _hasError[errorKey] = false;
          });
          return null;
        },
      ),
    );
  }

  List<Widget> _buildChildrenFields() {
    List<Widget> childrenWidgets = [];

    for (int i = 0; i < _children.length; i++) {
      childrenWidgets.add(
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withAlpha(20),
            borderRadius: BorderRadius.zero,
            border: Border.all(color: Colors.grey.withAlpha(80), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Child ${i + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.meaBlue,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeChild(i),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Child Name
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(30),
                  borderRadius: BorderRadius.zero,
                  border:
                      _hasError['child_${i}_name'] == true
                          ? Border.all(color: Colors.red, width: 1.0)
                          : Border.all(
                            color: Colors.grey.withAlpha(80),
                            width: 1.0,
                          ),
                ),
                child: TextFormField(
                  initialValue: _children[i].name,
                  style: GoogleFonts.poppins(
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Child Name *',
                    labelStyle: GoogleFonts.poppins(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    errorStyle: const TextStyle(height: 0),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _children[i].name = value;
                      _hasError['child_${i}_name'] = value.isEmpty;
                    });
                  },
                ),
              ),
              const SizedBox(height: 8),
              // Child Date of Birth
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(30),
                  borderRadius: BorderRadius.zero,
                  border:
                      _hasError['child_${i}_date_of_birth'] == true
                          ? Border.all(color: Colors.red, width: 1.0)
                          : Border.all(
                            color: Colors.grey.withAlpha(80),
                            width: 1.0,
                          ),
                ),
                child: TextFormField(
                  readOnly: true,
                  controller: TextEditingController(
                    text: _children[i].dateOfBirth,
                  ),
                  style: GoogleFonts.poppins(
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Date of Birth *',
                    labelStyle: GoogleFonts.poppins(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      color: Colors.black54,
                    ),
                    errorStyle: const TextStyle(height: 0),
                  ),
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1990),
                      lastDate: DateTime.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppTheme.meaRed,
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setState(() {
                        _children[i].dateOfBirth = DateFormat(
                          'yyyy-MM-dd',
                        ).format(picked);
                        _hasError['child_${i}_date_of_birth'] = false;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return childrenWidgets;
  }
}

class Child {
  String name;
  String dateOfBirth;

  Child({required this.name, required this.dateOfBirth});

  Map<String, dynamic> toJson() {
    return {'name': name, 'date_of_birth': dateOfBirth};
  }
}
