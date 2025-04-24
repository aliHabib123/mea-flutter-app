import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/error_message.dart';
import 'package:signature/signature.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  // Form controllers
  final _staffNumberController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();

  // Signature controller
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Error state tracking
  final Map<String, bool> _hasError = {};
  Map<String, List<String>>? _validationErrors;

  // Dropdown values
  String? _selectedBloodType;
  String? _selectedGender;

  // Profile picture
  File? _profilePictureFile;
  String? _profilePictureUrl;

  // Signature
  Uint8List? _signatureImage;
  String? _signatureUrl;
  bool _hasSignature = false;
  bool _signatureChanged = false;

  bool _isLoading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _staffNumberController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get user profile from API
      final response = await _authService.getUserProfile();

      setState(() {
        _user = response;

        // Populate form fields with user data
        _staffNumberController.text = _user?.staffNumber ?? '';
        _nameController.text = _user?.name ?? '';
        _emailController.text = _user?.email ?? '';
        _mobileController.text = _user?.mobile ?? '';
        _addressController.text = _user?.address ?? '';

        // Set dropdown values
        _selectedBloodType = _user?.bloodType;
        _selectedGender = _user?.gender;

        // Set profile picture URL
        _profilePictureUrl = _user?.profilePictureUrl;

        // Set signature URL
        _signatureUrl = _user?.signatureUrl;

        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _profilePictureFile = File(image.path);
        _profilePictureUrl = null; // Clear URL when new file is selected
      });
    }
  }

  Future<void> _clearSignature() async {
    setState(() {
      _signatureController.clear();
      _signatureImage = null;
      _hasSignature = false;
      _signatureUrl = null; // Clear the URL as well
      _signatureChanged =
          true; // Mark that signature has been changed (cleared)
    });
    debugPrint(
      'Signature cleared: hasSignature=$_hasSignature, signatureUrl=$_signatureUrl',
    );
  }

  Future<void> _saveSignature() async {
    if (_signatureController.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide a signature'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final signature = await _signatureController.toPngBytes();
    setState(() {
      _signatureImage = signature;
      _hasSignature = true;
      _signatureChanged = true; // Mark that signature has been changed
      _signatureUrl = null; // Clear URL when new signature is created
    });

    debugPrint('Signature saved: ${_signatureImage?.length} bytes');
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.meaRed,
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
    bool readOnly = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        readOnly: readOnly,
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          labelStyle: GoogleFonts.poppins(color: Colors.black54, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          errorStyle: const TextStyle(height: 0),
        ),
        validator:
            isRequired
                ? (value) {
                  if (value == null || value.isEmpty) {
                    setState(() {
                      _hasError[errorKey] = true;
                    });
                    return '';
                  }
                  setState(() {
                    _hasError[errorKey] = false;
                  });
                  return null;
                }
                : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.meaRed,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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

                        // Profile Picture Section
                        // _buildSectionHeader('Profile Picture'),
                        Center(
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: _pickProfilePicture,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey.shade200,
                                    image:
                                        _profilePictureFile != null
                                            ? DecorationImage(
                                              image: FileImage(
                                                _profilePictureFile!,
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                            : _profilePictureUrl != null
                                            ? DecorationImage(
                                              image: NetworkImage(
                                                _profilePictureUrl!,
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                            : null,
                                  ),
                                  child:
                                      _profilePictureFile == null &&
                                              _profilePictureUrl == null
                                          ? const Icon(
                                            Icons.person,
                                            size: 60,
                                            color: Colors.grey,
                                          )
                                          : null,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _pickProfilePicture,
                                icon: const Icon(Icons.photo_library),
                                label: const Text('Change Photo'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.meaBlue,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Personal Information Section
                        _buildSectionHeader('Personal Information'),

                        // Staff Number & Full Name in one row
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _staffNumberController,
                                label: 'Staff Number',
                                isRequired: true,
                                errorKey: 'staff_number',
                                readOnly:
                                    true, // Staff number shouldn't be editable
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _nameController,
                                label: 'Full Name',
                                isRequired: true,
                                errorKey: 'name',
                              ),
                            ),
                          ],
                        ),

                        // Email & Mobile Number in one row
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _emailController,
                                label: 'Email',
                                isRequired: true,
                                errorKey: 'email',
                                keyboardType: TextInputType.emailAddress,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _mobileController,
                                label: 'Mobile',
                                isRequired: true,
                                errorKey: 'mobile',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),

                        // Address
                        _buildTextField(
                          controller: _addressController,
                          label: 'Address',
                          isRequired: false,
                          errorKey: 'address',
                        ),

                        // Gender Dropdown
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withAlpha(30),
                            borderRadius: BorderRadius.zero,
                            border:
                                _hasError['gender'] == true
                                    ? Border.all(color: Colors.red, width: 1.0)
                                    : Border.all(
                                      color: Colors.grey.withAlpha(80),
                                      width: 1.0,
                                    ),
                          ),
                          child: InkWell(
                            onTap: () {
                              // Show bottom sheet for gender selection
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                builder: (context) {
                                  final genders = [
                                    {'display': 'Male', 'value': 'male'},
                                    {'display': 'Female', 'value': 'female'},
                                  ];

                                  return Container(
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.5,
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
                                          margin: const EdgeInsets.only(
                                            top: 10,
                                          ),
                                          width: 40,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withAlpha(51),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),

                                        // Title and close button
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            16,
                                            16,
                                            16,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Select Gender',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.normal,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap:
                                                    () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(),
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
                                                  child: const Icon(
                                                    Icons.close,
                                                    color: AppTheme.meaRed,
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
                                            itemCount: genders.length,
                                            itemBuilder: (context, index) {
                                              final item = genders[index];
                                              final bool isSelected =
                                                  _selectedGender ==
                                                  item['value'];

                                              return InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    _selectedGender =
                                                        item['value'];
                                                    _hasError['gender'] = false;
                                                  });
                                                  Navigator.of(context).pop();
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 12,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isSelected
                                                            ? AppTheme.meaRed
                                                                .withOpacity(
                                                                  0.1,
                                                                )
                                                            : Colors
                                                                .transparent,
                                                    border: Border(
                                                      bottom: BorderSide(
                                                        color: Colors.grey
                                                            .withOpacity(0.3),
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
                                                            fontSize: 16,
                                                            color:
                                                                Colors.black87,
                                                            fontWeight:
                                                                isSelected
                                                                    ? FontWeight
                                                                        .w600
                                                                    : FontWeight
                                                                        .normal,
                                                          ),
                                                        ),
                                                      ),
                                                      if (isSelected)
                                                        const Icon(
                                                          Icons.check,
                                                          color:
                                                              AppTheme.meaRed,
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
                                labelText: 'Gender',
                                labelStyle: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                suffixIcon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.black54,
                                ),
                                errorStyle: const TextStyle(height: 0),
                              ),
                              controller: TextEditingController(
                                text:
                                    _selectedGender != null
                                        ? {
                                          'male': 'Male',
                                          'female': 'Female',
                                        }[_selectedGender]
                                        : '',
                              ),
                            ),
                          ),
                        ),

                        // Blood Type Dropdown
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withAlpha(30),
                            borderRadius: BorderRadius.zero,
                            border:
                                _hasError['blood_type'] == true
                                    ? Border.all(color: Colors.red, width: 1.0)
                                    : Border.all(
                                      color: Colors.grey.withAlpha(80),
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
                                    {'display': 'A Positive', 'value': 'A+'},
                                    {'display': 'A Negative', 'value': 'A-'},
                                    {'display': 'B Positive', 'value': 'B+'},
                                    {'display': 'B Negative', 'value': 'B-'},
                                    {'display': 'AB Positive', 'value': 'AB+'},
                                    {'display': 'AB Negative', 'value': 'AB-'},
                                    {'display': 'O Positive', 'value': 'O+'},
                                    {'display': 'O Negative', 'value': 'O-'},
                                  ];

                                  return Container(
                                    height:
                                        MediaQuery.of(context).size.height *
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
                                          margin: const EdgeInsets.only(
                                            top: 10,
                                          ),
                                          width: 40,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withAlpha(51),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),

                                        // Title and close button
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            16,
                                            16,
                                            16,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Select Blood Type',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.normal,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap:
                                                    () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(),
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
                                                  child: const Icon(
                                                    Icons.close,
                                                    color: AppTheme.meaRed,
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
                                            itemCount: bloodTypes.length,
                                            itemBuilder: (context, index) {
                                              final item = bloodTypes[index];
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
                                                  Navigator.pop(context);
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 12,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isSelected
                                                            ? AppTheme.meaRed
                                                                .withOpacity(
                                                                  0.1,
                                                                )
                                                            : Colors
                                                                .transparent,
                                                    border: Border(
                                                      bottom: BorderSide(
                                                        color: Colors.grey
                                                            .withOpacity(0.3),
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
                                                            fontSize: 16,
                                                            color:
                                                                Colors.black87,
                                                            fontWeight:
                                                                isSelected
                                                                    ? FontWeight
                                                                        .w600
                                                                    : FontWeight
                                                                        .normal,
                                                          ),
                                                        ),
                                                      ),
                                                      if (isSelected)
                                                        const Icon(
                                                          Icons.check,
                                                          color:
                                                              AppTheme.meaRed,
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
                                labelText: 'Blood Type',
                                labelStyle: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                suffixIcon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.black54,
                                ),
                                errorStyle: const TextStyle(height: 0),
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

                        // Signature Section
                        _buildSectionHeader('Signature'),

                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              if (_hasSignature && _signatureImage != null)
                                // Show saved signature
                                Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Image.memory(
                                    _signatureImage!,
                                    fit: BoxFit.contain,
                                  ),
                                )
                              else if (_signatureUrl != null &&
                                  !_signatureChanged)
                                // Show signature from URL only if it hasn't been changed/cleared
                                Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Image.network(
                                    _signatureUrl!,
                                    fit: BoxFit.contain,
                                    loadingBuilder: (
                                      context,
                                      child,
                                      loadingProgress,
                                    ) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                        ),
                                      );
                                    },
                                  ),
                                )
                              else
                                // Signature pad
                                Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Signature(
                                    controller: _signatureController,
                                    backgroundColor: Colors.white,
                                  ),
                                ),

                              // Signature actions
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    TextButton.icon(
                                      onPressed: _clearSignature,
                                      icon: const Icon(Icons.clear),
                                      label: const Text('Clear'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                    if (!_hasSignature &&
                                        (_signatureUrl == null ||
                                            _signatureChanged))
                                      TextButton.icon(
                                        onPressed: _saveSignature,
                                        icon: const Icon(Icons.check),
                                        label: const Text('Save'),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.green,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Save Button
                        Center(
                          child: ElevatedButton(
                            onPressed:
                                _isLoading
                                    ? null
                                    : () async {
                                      // Validate form
                                      if (_formKey.currentState!.validate()) {
                                        try {
                                          setState(() {
                                            _isLoading = true;
                                          });

                                          // Debug log
                                          debugPrint('Updating profile with:');
                                          debugPrint(
                                            'Name: ${_nameController.text}',
                                          );
                                          debugPrint(
                                            'Email: ${_emailController.text}',
                                          );
                                          debugPrint(
                                            'Mobile: ${_mobileController.text}',
                                          );
                                          debugPrint(
                                            'Address: ${_addressController.text}',
                                          );
                                          debugPrint(
                                            'Gender: $_selectedGender',
                                          );
                                          debugPrint(
                                            'Blood Type: $_selectedBloodType',
                                          );
                                          debugPrint(
                                            'Has profile picture: ${_profilePictureFile != null}',
                                          );
                                          debugPrint(
                                            'Has signature: $_hasSignature',
                                          );

                                          // Determine if we need to clear the signature
                                          final shouldClearSignature =
                                              _signatureChanged &&
                                              !_hasSignature;
                                          debugPrint(
                                            'Should clear signature: $shouldClearSignature',
                                          );

                                          // Update profile
                                          final updatedUser = await _authService
                                              .updateUserProfile(
                                                name: _nameController.text,
                                                email: _emailController.text,
                                                mobile: _mobileController.text,
                                                address:
                                                    _addressController.text,
                                                gender: _selectedGender,
                                                bloodType: _selectedBloodType,
                                                profilePictureFile:
                                                    _profilePictureFile,
                                                signatureBytes:
                                                    (_hasSignature &&
                                                            _signatureChanged)
                                                        ? _signatureImage
                                                        : null,
                                                clearSignature:
                                                    shouldClearSignature,
                                              );

                                          debugPrint(
                                            'Sending signature: ${(_hasSignature && _signatureChanged) ? 'Yes' : 'No'}',
                                          );

                                          debugPrint(
                                            'Profile updated successfully: ${updatedUser.name}',
                                          );

                                          if (mounted) {
                                            final scaffoldMessenger =
                                                ScaffoldMessenger.of(context);
                                            scaffoldMessenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Profile updated successfully',
                                                ),
                                                backgroundColor: Colors.green,
                                                duration: Duration(seconds: 2),
                                              ),
                                            );

                                            // Wait for snackbar to be visible before popping
                                            await Future.delayed(
                                              const Duration(milliseconds: 500),
                                            );
                                            if (mounted) {
                                              Navigator.pop(context);
                                            }
                                          }
                                        } catch (e) {
                                          setState(() {
                                            _isLoading = false;
                                          });

                                          debugPrint(
                                            'Error updating profile: $e',
                                          );

                                          if (e.toString().contains(
                                            'Exception: {',
                                          )) {
                                            // Handle validation errors
                                            try {
                                              final errorString = e
                                                  .toString()
                                                  .replaceFirst(
                                                    'Exception: ',
                                                    '',
                                                  );
                                              debugPrint(
                                                'Error string: $errorString',
                                              );

                                              final errorMap =
                                                  jsonDecode(
                                                        errorString.replaceAll(
                                                          '\'',
                                                          '"',
                                                        ),
                                                      )
                                                      as Map<String, dynamic>;

                                              final formattedErrors =
                                                  <String, List<String>>{};
                                              errorMap.forEach((key, value) {
                                                if (value is List) {
                                                  formattedErrors[key] =
                                                      value
                                                          .map(
                                                            (e) => e.toString(),
                                                          )
                                                          .toList();
                                                } else {
                                                  formattedErrors[key] = [
                                                    value.toString(),
                                                  ];
                                                }
                                              });

                                              setState(() {
                                                _validationErrors =
                                                    formattedErrors;
                                              });
                                              debugPrint(
                                                'Validation errors: $_validationErrors',
                                              );
                                            } catch (parseError) {
                                              debugPrint(
                                                'Error parsing validation errors: $parseError',
                                              );
                                              if (mounted) {
                                                final scaffoldMessenger =
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    );
                                                scaffoldMessenger.showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Failed to parse validation errors: $parseError',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                            }
                                          } else {
                                            // Handle other errors
                                            if (mounted) {
                                              final scaffoldMessenger =
                                                  ScaffoldMessenger.of(context);
                                              scaffoldMessenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Failed to update profile: ${e.toString()}',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      }
                                    },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.meaRed,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: Text(
                              'SAVE CHANGES',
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
                  ),
                ),
              ),
    );
  }
}
