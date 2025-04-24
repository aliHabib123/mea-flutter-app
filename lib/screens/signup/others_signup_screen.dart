import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/api/registration_validator.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/widgets/custom_dropdown.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/error_message.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';
import 'package:mea_mobile/screens/payment/payment_options_screen.dart';
import 'dart:io';
import 'dart:typed_data';

class OthersSignUpScreen extends StatefulWidget {
  const OthersSignUpScreen({super.key});

  @override
  State<OthersSignUpScreen> createState() => _OthersSignUpScreenState();
}

class _OthersSignUpScreenState extends State<OthersSignUpScreen> {
  // Validation errors from API
  Map<String, List<String>>? _validationErrors;
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Form controllers
  final _staffNoController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  // Username field removed as requested
  final _passwordController = TextEditingController();
  // Confirm password field removed as requested

  // Signature controller
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Error state tracking
  final Map<String, bool> _hasError = {};

  // Dropdown values
  Map<String, String>? _selectedBloodType;
  Map<String, String>? _selectedGender;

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
    // Username controller removed
    _passwordController.dispose();
    // Confirm password controller removed
    _scrollController.dispose();
    super.dispose();
  }

  // Helper method to get the title map from the internal value
  Map<String, String>? _getTitleMap(String value) {
    final List<Map<String, String>> titleOptions = [
      {'display': 'Guest', 'value': 'others-guest'},
      {'display': 'Partner', 'value': 'others-partner'},
      {'display': 'Visitor', 'value': 'others-visitor'},
      {'display': 'Contractor', 'value': 'others-contractor'},
    ];

    for (var option in titleOptions) {
      if (option['value'] == value) {
        return option;
      }
    }

    return null;
  }

  // We don't need the helper methods for blood type and gender
  // since we're using the Map<String, String> directly in the dropdowns

  // Validate all dropdowns
  bool _validateDropdowns() {
    bool isValid = true;
    setState(() {
      // Title validation
      if (_titleController.text.isEmpty) {
        _hasError['title'] = true;
        isValid = false;
      } else {
        _hasError['title'] = false;
      }

      // Blood Type validation (now optional)
      if (_selectedBloodType == null) {
        // No validation error for missing blood type
        _hasError['bloodType'] = false;
      } else {
        _hasError['bloodType'] = false;
      }

      // Gender validation
      if (_selectedGender == null) {
        _hasError['gender'] = true;
        isValid = false;
      } else {
        _hasError['gender'] = false;
      }

      // Profile Picture validation (now optional)
      if (_profilePicturePath == null) {
        // No validation error for missing profile picture
        _hasError['profilePicture'] = false;
      } else {
        _hasError['profilePicture'] = false;
      }

      if (!_hasSignature) {
        _hasError['signature'] = true;
        isValid = false;
      } else {
        _hasError['signature'] = false;
      }
    });

    return isValid;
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
                    controller: _scrollController,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),

                          // Title
                          Text(
                            'Guest Sign Up',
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
                                'Create your guest account',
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

                          const SizedBox(height: 10),

                          // Have an account? Sign in text
                          RichText(
                            text: TextSpan(
                              text: "Already have an account? ",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Sign in',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.meaRed,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer:
                                      TapGestureRecognizer()
                                        ..onTap = () {
                                          // Navigate to sign in screen
                                          Navigator.pushReplacementNamed(
                                            context,
                                            '/signin',
                                          );
                                        },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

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
                                        label: 'ID Number',
                                        isRequired: false,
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
                                                        : 'Profile Picture',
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
                                      child: CustomDropdown<
                                        Map<String, String>
                                      >(
                                        hint: '*Title',
                                        value:
                                            _titleController.text.isEmpty
                                                ? null
                                                : _getTitleMap(
                                                  _titleController.text,
                                                ),
                                        items: [
                                          {
                                            'display': 'Guest',
                                            'value': 'others-guest',
                                          },
                                          {
                                            'display': 'Partner',
                                            'value': 'others-partner',
                                          },
                                          {
                                            'display': 'Visitor',
                                            'value': 'others-visitor',
                                          },
                                          {
                                            'display': 'Contractor',
                                            'value': 'others-contractor',
                                          },
                                        ],
                                        hasError: _hasError['title'] == true,
                                        isRequired: true,
                                        itemAsString:
                                            (item) => item['display']!,
                                        onChanged: (value) {
                                          setState(() {
                                            _titleController.text =
                                                value != null
                                                    ? value['value']!
                                                    : '';
                                            _hasError['title'] = value == null;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Blood Type dropdown
                                    Expanded(
                                      child:
                                          CustomDropdown<Map<String, String>>(
                                            hint: 'Blood Type',
                                            value: _selectedBloodType,
                                            items: [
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
                                            ],
                                            hasError:
                                                _hasError['bloodType'] == true,
                                            isRequired: true,
                                            itemAsString:
                                                (item) => item['display']!,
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
                                      child: CustomDropdown<
                                        Map<String, String>
                                      >(
                                        hint: '*Gender',
                                        value: _selectedGender,
                                        items: [
                                          {'display': 'Male', 'value': 'male'},
                                          {
                                            'display': 'Female',
                                            'value': 'female',
                                          },
                                          {
                                            'display': 'Other',
                                            'value': 'other',
                                          },
                                        ],
                                        hasError: _hasError['gender'] == true,
                                        isRequired: true,
                                        itemAsString:
                                            (item) => item['display']!,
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

                                // Username field removed as requested
                                const SizedBox(height: 8),

                                // Password
                                _buildPasswordField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  isRequired: true,
                                  confirmPasswordController: null,
                                ),

                                // Password requirements hint
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4,
                                    left: 8,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Password must be at least 6 characters',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white70,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 30),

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

                                // Register Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: _submitForm,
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

  // Form submission method
  Future<void> _submitForm() async {
    setState(() {
      // Reset all error states
      _hasError.clear();
      _validationErrors = null;
    });

    // Validate form fields
    final formValid = _formKey.currentState!.validate();

    // Validate dropdowns
    final dropdownsValid = _validateDropdowns();

    // Return if any validation fails
    if (!formValid || !dropdownsValid) {
      return;
    }

    // Show loading dialog with animation
    LoadingDialog.show(context, message: 'Processing your registration...');

    try {
      // Convert profile picture to Uint8List
      final Uint8List profilePictureBytes =
          await _profilePictureFile!.readAsBytes();

      // Register user using auth service
      final authService = AuthService();
      await authService.registerCabinCrew(
        name: _fullNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        passwordConfirmation:
            _passwordController
                .text, // Using password as confirmation since confirm field was removed
        staffNumber: _staffNoController.text,
        username:
            _emailController
                .text, // Using email as username since username field was removed
        mobile: _mobileController.text,
        address: _addressController.text,
        profilePicture: profilePictureBytes,
        signature: _signatureImage,
        gender: _selectedGender?['value'],
        bloodType: _selectedBloodType?['value'],
        title: _titleController.text,
      );

      // Close loading dialog
      LoadingDialog.hide(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful!'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to home screen and remove all previous routes
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
    } catch (e) {
      // Close loading dialog
      LoadingDialog.hide(context);

      if (e is ApiException) {
        // Handle validation errors
        if (e.isValidationError) {
          final errors = e.validationErrors;

          // For debugging
          print('Validation errors: $errors');

          // Update UI with validation errors
          setState(() {
            _validationErrors = errors;

            // Mark fields with errors
            if (errors.containsKey('email')) {
              _hasError['email'] = true;
            }
            // Username validation removed
            if (errors.containsKey('staff_number')) {
              _hasError['staffNo'] = true;
            }
            if (errors.containsKey('mobile')) {
              _hasError['mobile'] = true;
            }
            if (errors.containsKey('password')) {
              _hasError['password'] = true;
            }

            // Scroll to the top of the form to show validation errors
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                );
              }
            });
          });
        } else {
          // Show general API error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: Colors.red),
          );
        }
      } else {
        // Show unexpected error
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Draw Your Signature',
                    style: GoogleFonts.poppins(
                      color: Colors.black,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: AppTheme.meaRed, size: 24),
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

  // Special field for password with additional validation
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    TextEditingController? confirmPasswordController,
  }) {
    final fieldKey = label.toLowerCase().replaceAll(' ', '_');
    final isConfirmPassword = confirmPasswordController != null;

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
        obscureText: true,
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

          // Password length validation
          if (!isConfirmPassword && value != null && value.length < 6) {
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
