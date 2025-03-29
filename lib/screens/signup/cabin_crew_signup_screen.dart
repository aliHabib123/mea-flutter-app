import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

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
  final _signatureController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Error state tracking
  final Map<String, bool> _hasError = {};

  // Dropdown values
  String? _selectedBloodType;
  String? _selectedGender;

  // Profile picture
  String? _profilePicturePath;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.signinBackground),
            fit: BoxFit.cover,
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
                                      child: Container(
                                        height: 40,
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
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                    ),
                                                child: Text(
                                                  _profilePicturePath ??
                                                      '*Profile Picture',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    color: Colors.white70,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                // Handle image selection
                                                setState(() {
                                                  _profilePicturePath =
                                                      'image_selected.jpg';
                                                  _hasError['profilePicture'] =
                                                      false;
                                                });
                                              },
                                              style: TextButton.styleFrom(
                                                backgroundColor:
                                                    Colors.transparent,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                    ),
                                              ),
                                              child: const Text(
                                                'Choose Image',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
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
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(128),
                                          border:
                                              _hasError['title'] == true
                                                  ? Border.all(
                                                    color: Colors.red,
                                                    width: 1.0,
                                                  )
                                                  : null,
                                        ),
                                        child: DropdownButtonFormField<String>(
                                          value:
                                              _titleController.text.isEmpty
                                                  ? null
                                                  : _titleController.text,
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                            errorStyle: const TextStyle(
                                              height: 0,
                                              fontSize: 0,
                                              color: Colors.transparent,
                                            ),
                                            errorBorder: InputBorder.none,
                                            focusedErrorBorder:
                                                InputBorder.none,
                                          ),
                                          dropdownColor: Colors.black87,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                          hint: Text(
                                            '*Title',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.white,
                                          ),
                                          isExpanded: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _titleController.text =
                                                  value ?? '';
                                              _hasError['title'] = false;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              setState(() {
                                                _hasError['title'] = true;
                                              });
                                              return '';
                                            }
                                            return null;
                                          },
                                          items:
                                              [
                                                'Mr.',
                                                'Mrs.',
                                                'Ms.',
                                                'Dr.',
                                                'Prof.',
                                              ].map<DropdownMenuItem<String>>((
                                                String value,
                                              ) {
                                                return DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(value),
                                                );
                                              }).toList(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Blood Type dropdown
                                    Expanded(
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(128),
                                          border:
                                              _hasError['bloodType'] == true
                                                  ? Border.all(
                                                    color: Colors.red,
                                                    width: 1.0,
                                                  )
                                                  : null,
                                        ),
                                        child: DropdownButtonFormField<String>(
                                          value: _selectedBloodType,
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                            errorStyle: const TextStyle(
                                              height: 0,
                                              fontSize: 0,
                                              color: Colors.transparent,
                                            ),
                                            errorBorder: InputBorder.none,
                                            focusedErrorBorder:
                                                InputBorder.none,
                                          ),
                                          dropdownColor: Colors.black87,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                          hint: Text(
                                            '*Blood Type',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.white,
                                          ),
                                          isExpanded: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedBloodType = value;
                                              _hasError['bloodType'] = false;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              setState(() {
                                                _hasError['bloodType'] = true;
                                              });
                                              return '';
                                            }
                                            return null;
                                          },
                                          items:
                                              [
                                                'A+',
                                                'A-',
                                                'B+',
                                                'B-',
                                                'AB+',
                                                'AB-',
                                                'O+',
                                                'O-',
                                              ].map<DropdownMenuItem<String>>((
                                                String value,
                                              ) {
                                                return DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(value),
                                                );
                                              }).toList(),
                                        ),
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
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(128),
                                          border:
                                              _hasError['gender'] == true
                                                  ? Border.all(
                                                    color: Colors.red,
                                                    width: 1.0,
                                                  )
                                                  : null,
                                        ),
                                        child: DropdownButtonFormField<String>(
                                          value: _selectedGender,
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                            errorStyle: const TextStyle(
                                              height: 0,
                                              fontSize: 0,
                                              color: Colors.transparent,
                                            ),
                                            errorBorder: InputBorder.none,
                                            focusedErrorBorder:
                                                InputBorder.none,
                                          ),
                                          dropdownColor: Colors.black87,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                          hint: Text(
                                            '*Gender',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.arrow_drop_down,
                                            color: Colors.white,
                                          ),
                                          isExpanded: true,
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedGender = value;
                                              _hasError['gender'] = false;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              setState(() {
                                                _hasError['gender'] = true;
                                              });
                                              return '';
                                            }
                                            return null;
                                          },
                                          items:
                                              [
                                                'Male',
                                                'Female',
                                                'Other',
                                              ].map<DropdownMenuItem<String>>((
                                                String value,
                                              ) {
                                                return DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(value),
                                                );
                                              }).toList(),
                                        ),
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
                                _buildTextField(
                                  controller: _signatureController,
                                  label: 'Signature',
                                  isRequired: true,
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
                                      if (_formKey.currentState!.validate()) {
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
