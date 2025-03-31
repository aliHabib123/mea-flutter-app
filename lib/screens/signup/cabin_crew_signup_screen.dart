import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/widgets/custom_dropdown.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';
import 'dart:io';
import 'dart:typed_data';

class CabinCrewSignUpScreen extends StatefulWidget {
  const CabinCrewSignUpScreen({super.key});

  @override
  State<CabinCrewSignUpScreen> createState() => _CabinCrewSignUpScreenState();
}

class _CabinCrewSignUpScreenState extends State<CabinCrewSignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _staffNoController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Signature controller
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Error state tracking
  final Map<String, bool> _hasError = {};

  // Dropdown values
  String? _selectedBloodType;
  String? _selectedGender;

  // Profile picture
  File? _profilePictureFile;
  String? _profilePicturePath;

  // Signature
  Uint8List? _signatureImage;
  bool _hasSignature = false;

  @override
  void dispose() {
    _staffNoController.dispose();
    _fullNameController.dispose();
    _titleController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _signatureController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Validate all dropdowns
  void _validateDropdowns() {
    setState(() {
      if (_titleController.text.isEmpty) {
        _hasError['title'] = true;
      }
      if (_selectedBloodType == null) {
        _hasError['bloodType'] = true;
      }
      if (_selectedGender == null) {
        _hasError['gender'] = true;
      }
      if (_profilePicturePath == null) {
        _hasError['profilePicture'] = true;
      }
      if (!_hasSignature) {
        _hasError['signature'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.signupBackground),
            fit: BoxFit.none,
            alignment: Alignment.topCenter,
            scale: 2.2,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(color: Colors.black.withAlpha(100)),
          child: SafeArea(
            child: Column(
              children: [
                // Main scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),

                          // Title
                          Text(
                            'Sign Up',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Subtitle with underline
                          Column(
                            children: [
                              Text(
                                'Sign up to get started',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                width: 100,
                                height: 1,
                                color: Colors.white,
                                margin: const EdgeInsets.only(top: 4),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),

                          // Form
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // First row: Staff No and Profile Picture
                                Row(
                                  children: [
                                    // Staff No
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _staffNoController,
                                        label: 'Staff No',
                                        isRequired: true,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Profile Picture
                                    Expanded(
                                      child: InkWell(
                                        onTap: _pickImage,
                                        child: Container(
                                          height:
                                              50, // Match other input heights
                                          decoration: BoxDecoration(
                                            color: Colors.black.withAlpha(128),
                                            border:
                                                _hasError['profilePicture'] ==
                                                        true
                                                    ? Border.all(
                                                      color: Colors.red,
                                                      width: 1.0,
                                                    )
                                                    : null,
                                          ),
                                          child: Row(
                                            children: [
                                              if (_profilePictureFile !=
                                                  null) ...[
                                                // Show selected image preview
                                                Container(
                                                  width: 40,
                                                  height: 40,
                                                  margin: const EdgeInsets.only(
                                                    left: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    image: DecorationImage(
                                                      image: FileImage(
                                                        _profilePictureFile!,
                                                      ),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                              ],
                                              Expanded(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                      ),
                                                  child: Text(
                                                    _profilePictureFile != null
                                                        ? 'Change'
                                                        : '*Profile Picture',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 14,
                                                      color: Colors.white70,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Full Name
                                _buildTextField(
                                  controller: _fullNameController,
                                  label: 'Full Name',
                                  isRequired: true,
                                ),

                                const SizedBox(height: 8),

                                // Row: Title and Blood Type
                                Row(
                                  children: [
                                    // Title dropdown
                                    Expanded(
                                      child: CustomDropdown<String>(
                                        hint: '*Title',
                                        value:
                                            _titleController.text.isEmpty
                                                ? null
                                                : _titleController.text,
                                        items: [
                                          'Mr.',
                                          'Mrs.',
                                          'Ms.',
                                          'Dr.',
                                          'Prof.',
                                        ],
                                        hasError: _hasError['title'] == true,
                                        isRequired: true,
                                        itemAsString: (item) => item,
                                        onChanged: (value) {
                                          setState(() {
                                            _titleController.text = value ?? '';
                                            _hasError['title'] = value == null;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Blood Type dropdown
                                    Expanded(
                                      child: CustomDropdown<String>(
                                        hint: '*Blood Type',
                                        value: _selectedBloodType,
                                        items: [
                                          'A+',
                                          'A-',
                                          'B+',
                                          'B-',
                                          'AB+',
                                          'AB-',
                                          'O+',
                                          'O-',
                                        ],
                                        hasError:
                                            _hasError['bloodType'] == true,
                                        isRequired: true,
                                        itemAsString: (item) => item,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedBloodType = value;
                                            _hasError['bloodType'] =
                                                value == null;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Row: Gender
                                Row(
                                  children: [
                                    // Gender dropdown
                                    Expanded(
                                      child: CustomDropdown<String>(
                                        hint: '*Gender',
                                        value: _selectedGender,
                                        items: ['Male', 'Female', 'Other'],
                                        hasError: _hasError['gender'] == true,
                                        isRequired: true,
                                        itemAsString: (item) => item,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedGender = value;
                                            _hasError['gender'] = value == null;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Address
                                _buildTextField(
                                  controller: _addressController,
                                  label: 'Address',
                                  isRequired: true,
                                ),

                                const SizedBox(height: 8),

                                // Row: Email and Mobile
                                Row(
                                  children: [
                                    // Email
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _emailController,
                                        label: 'Email Address',
                                        isRequired: true,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Mobile
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _mobileController,
                                        label: 'Mobile',
                                        isRequired: true,
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Signature
                                InkWell(
                                  onTap: _showSignaturePad,
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(128),
                                      border:
                                          _hasError['signature'] == true
                                              ? Border.all(
                                                color: Colors.red,
                                                width: 1.0,
                                              )
                                              : null,
                                    ),
                                    child: Row(
                                      children: [
                                        if (_signatureImage != null) ...[
                                          // Show signature preview
                                          Container(
                                            width: 80,
                                            height: 40,
                                            margin: const EdgeInsets.only(
                                              left: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withAlpha(
                                                180,
                                              ),
                                              image: DecorationImage(
                                                image: MemoryImage(
                                                  _signatureImage!,
                                                ),
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                            child: Text(
                                              _hasSignature
                                                  ? 'Change'
                                                  : '*Signature',
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                color: Colors.white70,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // Username
                                _buildTextField(
                                  controller: _usernameController,
                                  label: 'Username',
                                  isRequired: true,
                                ),

                                const SizedBox(height: 8),

                                // Password
                                _buildTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  isRequired: true,
                                  isPassword: true,
                                ),

                                const SizedBox(height: 8),

                                // Confirm Password
                                _buildTextField(
                                  controller: _confirmPasswordController,
                                  label: 'Confirm Password',
                                  isRequired: true,
                                  isPassword: true,
                                ),

                                const SizedBox(height: 30),

                                // Register Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _validateDropdowns();
                                      if (_formKey.currentState!.validate() &&
                                          !_hasError.containsValue(true)) {
                                        // Handle registration
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Registration successful',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.meaRed,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'PAY TO REGISTER',
                                      style: GoogleFonts.poppins(
                                        fontSize: 20,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Image picker function
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _profilePictureFile = File(image.path);
          _profilePicturePath = image.name;
          _hasError['profilePicture'] = false;
        });
      }
    } catch (e) {
      // Handle any errors
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  // Show signature pad dialog
  Future<void> _showSignaturePad() async {
    _signatureController.clear();

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            titlePadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            title: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Draw Your Signature',
                    style: GoogleFonts.poppins(color: Colors.black, fontSize: 18),
                    textAlign: TextAlign.left,
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.meaRed,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            contentPadding: EdgeInsets.all(0),
            content: Container(
              width: MediaQuery.of(context).size.width * 0.95,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.zero,
              ),
              child: Signature(
                controller: _signatureController,
                backgroundColor: Colors.white,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _signatureController.clear();
                },
                child: Text(
                  'Clear',
                  style: GoogleFonts.poppins(color: Colors.black),
                ),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.meaRed,
                ),
                onPressed: () async {
                  if (_signatureController.isNotEmpty) {
                    final signature = await _signatureController.toPngBytes();
                    if (signature != null) {
                      setState(() {
                        _signatureImage = signature;
                        _hasSignature = true;
                        _hasError['signature'] = false;
                      });
                    }
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please draw your signature'),
                      ),
                    );
                  }
                },
                child: Text(
                  'Save',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isRequired = false,
    bool isPassword = false,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    final fieldKey = label.toLowerCase().replaceAll(' ', '_');

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(128),
        border:
            _hasError[fieldKey] == true
                ? Border.all(color: Colors.red, width: 1.0)
                : null,
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 16,
          ),
          hintText: isRequired ? '*$label' : label,
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
          errorStyle: const TextStyle(
            height: 0,
            fontSize: 0,
            color: Colors.transparent,
          ),
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            setState(() {
              _hasError[fieldKey] = true;
            });
            return '';
          }
          setState(() {
            _hasError[fieldKey] = false;
          });
          return null;
        },
        onChanged: (value) {
          if (_hasError[fieldKey] == true) {
            setState(() {
              _hasError[fieldKey] = false;
            });
          }
        },
      ),
    );
  }
}
