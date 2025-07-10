import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/custom_dropdown.dart';
import 'package:mea_mobile/widgets/error_message.dart';
import 'package:mea_mobile/constants/app_constants.dart';

class ForceProfileUpdatePanel extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  const ForceProfileUpdatePanel({super.key, this.initialData});

  @override
  State<ForceProfileUpdatePanel> createState() =>
      _ForceProfileUpdatePanelState();
}

class _ForceProfileUpdatePanelState extends State<ForceProfileUpdatePanel> {
  final Map<String, bool> _hasError = {}; // Track error state for each field
  Map<String, List<String>>? _validationErrors;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _staffNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _passwordsMatch = true;

  String? _selectedGender;
  String? _selectedBloodType;
  String? _selectedUserType;
  String? _selectedUserPosition;
  File? _profilePictureFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    if (data != null) {
      _nameController.text = data['name'] ?? '';
      _emailController.text = data['email'] ?? '';
      _mobileController.text = data['mobile'] ?? '';
      _addressController.text = data['address'] ?? '';
      _staffNumberController.text = data['staff_number'] ?? '';
      _selectedGender = data['gender'];
      _selectedBloodType = data['blood_type'];
      _selectedUserType = data['user_type'] ?? data['user_type_string'];
      _selectedUserPosition = data['user_position'];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _staffNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _profilePictureFile = File(image.path));
    }
  }

  // Signature functionality removed

  bool get _isSpecialTitle =>
      _selectedUserType == 'cabin-crew' ||
      _selectedUserType == 'supervisor' ||
      _selectedUserType == 'ilm';

  Future<void> _submit() async {
    // Check if passwords match
    setState(() {
      _passwordsMatch =
          _passwordController.text == _confirmPasswordController.text;
    });

    // Return early if passwords don't match
    if (!_passwordsMatch) {
      return;
    }

    // Validate all fields and set error states
    final isSpecialTitle = _isSpecialTitle;
    // Check if user is a non-regular type
    final isNonRegularUser = _selectedUserType != 'regular';
    
    final fieldChecks = {
      'name': _nameController.text.trim().isNotEmpty,
      'staffNumber': !isNonRegularUser || _staffNumberController.text.trim().isNotEmpty, // Optional for non-regular users, not checked for regular users
      'email': _emailController.text.trim().isNotEmpty,
      'mobile': _mobileController.text.trim().isNotEmpty,
      'address': _addressController.text.trim().isNotEmpty,
      'gender': _selectedGender != null && _selectedGender!.isNotEmpty,
      'bloodType': _selectedBloodType != null && _selectedBloodType!.isNotEmpty,
      'title': _selectedUserType != null && _selectedUserType!.isNotEmpty,
      'userPosition': _selectedUserPosition != null && _selectedUserPosition!.isNotEmpty,
      'password':
          _passwordController.text.isNotEmpty &&
          _passwordController.text.length >= 6,
      'confirmPassword': _confirmPasswordController.text.isNotEmpty,
      'profile_picture': !isSpecialTitle || _profilePictureFile != null,
    };
    setState(() {
      for (final entry in fieldChecks.entries) {
        _hasError[entry.key] = !entry.value;
      }
    });
    if (fieldChecks.values.any((v) => v == false)) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();
      final fields = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'address': _addressController.text.trim(),
        'gender': _selectedGender,
        'blood_type': _selectedBloodType,
        'user_type': _selectedUserType,
        'user_position': _selectedUserPosition,
        'staff_number': _staffNumberController.text.trim(),
        'password': _passwordController.text,
      };
      // Build FormData for multipart upload
      FormData formData = FormData.fromMap({
        ...fields,
        if (_profilePictureFile != null)
          'profile_picture': await MultipartFile.fromFile(
            _profilePictureFile!.path,
          ),
      });

      // Store context before async operation
      final navigatorContext = context;

      final response = await apiService.post(
        '/api/user/profile',
        data: formData,
      );

      if (response['success'] == true) {
        // Check if profile picture was updated
        final bool profilePictureChanged = _profilePictureFile != null;

        if (mounted) {
          try {
            // Get the auth service
            final authService = AuthService();

            // First update the user profile from the API to ensure we have the latest data
            final refreshedUser = await authService.getUserProfile();
            debugPrint(
              'PROFILE UPDATE: Profile refreshed from server: ${refreshedUser.name}',
            );
            debugPrint(
              'PROFILE UPDATE: New profile picture URL: ${refreshedUser.profilePictureUrl ?? "none"}',
            );

            // If profile picture was changed, refresh it in the background
            if (profilePictureChanged) {
              // Use a microtask to run this in the background after current execution
              Future.microtask(() async {
                debugPrint(
                  'PROFILE UPDATE: Attempting to refresh profile picture cache in background',
                );
                final refreshSuccess =
                    await authService.refreshProfilePicture();
                debugPrint(
                  'PROFILE UPDATE: Background profile picture refresh ${refreshSuccess ? 'successful' : 'failed'}',
                );
              });
            }

            // Navigate to home screen after profile update and refresh
            Navigator.of(navigatorContext).pushReplacementNamed('/home');
          } catch (e) {
            debugPrint('PROFILE UPDATE: Error refreshing profile: $e');
            // Still navigate to home screen even if refresh fails
            Navigator.of(navigatorContext).pushReplacementNamed('/home');
          }
        }
      } else if (response['errors'] != null && response['errors'] is Map) {
        if (!mounted) return;
        setState(() {
          _validationErrors = (response['errors'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, List<String>.from(value)),
          );
        });
      } else {
        if (!mounted) return;
        setState(() {
          _validationErrors = {
            'general': [response['message'] ?? 'Profile update failed'],
          };
        });
      }
    } catch (e) {
      setState(() {
        _validationErrors = {
          'general': ['Error: ${e.toString()}'],
        };
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image and overlay
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.signupBackground),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(color: Colors.black.withAlpha(100)),
        ),
        // Main content with transparent Scaffold
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(''),
            automaticallyImplyLeading: false,
          ),
          body: AbsorbPointer(
            absorbing: _isLoading,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_validationErrors != null &&
                          _validationErrors!.isNotEmpty)
                        ValidationErrorDisplay(
                          errors: _validationErrors!,
                          onDismiss: () {
                            setState(() => _validationErrors = null);
                          },
                        ),
                      Text(
                        'Update Your Profile',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      // Only show staff number field for non-regular user types
      if (_selectedUserType != 'regular')
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                _nameController,
                'Full Name',
                true,
                fieldKey: 'name',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                _staffNumberController,
                'Staff Number',
                false, // Make it optional
                fieldKey: 'staffNumber',
              ),
            ),
          ],
        )
      else
        // Regular users only see the full name field
        _buildTextField(
          _nameController,
          'Full Name',
          true,
          fieldKey: 'name',
        ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _emailController,
                              'Email',
                              true,
                              keyboardType: TextInputType.emailAddress,
                              fieldKey: 'email',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _mobileController,
                              'Mobile',
                              true,
                              keyboardType: TextInputType.phone,
                              fieldKey: 'mobile',
                            ),
                          ),
                        ],
                      ),
                      _buildTextField(
                        _addressController,
                        'Address',
                        true,
                        fieldKey: 'address',
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownField(
                              'Gender',
                              genderOptions,
                              _selectedGender,
                              (val) => setState(() => _selectedGender = val),
                              fieldKey: 'gender',
                              isRequired: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDropdownField(
                              'Blood Type',
                              bloodTypesOptions,
                              _selectedBloodType,
                              (val) => setState(() => _selectedBloodType = val),
                              fieldKey: 'bloodType',
                              isRequired: true,
                            ),
                          ),
                        ],
                      ),
                      _buildDropdownField(
                        'Title',
                        userTypeOptions,
                        _selectedUserType,
                        (val) => setState(() => _selectedUserType = val),
                        fieldKey: 'title',
                        isRequired: true,
                      ),
                      const SizedBox(height: 16),
                      _buildDropdownField(
                        'Position',
                        userPositionOptions,
                        _selectedUserPosition,
                        (val) => setState(() => _selectedUserPosition = val),
                        fieldKey: 'userPosition',
                        isRequired: true,
                      ),
                      _buildPasswordField(
                        fieldKey: 'password',
                        controller: _passwordController,
                        label: 'Password',
                        obscure: _obscurePassword,
                        toggleObscure:
                            () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                        isConfirmField: false,
                      ),
                      const SizedBox(height: 10),
                      _buildPasswordField(
                        fieldKey: 'confirmPassword',
                        controller: _confirmPasswordController,
                        label: 'Confirm Password',
                        obscure: _obscureConfirmPassword,
                        toggleObscure:
                            () => setState(
                              () =>
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword,
                            ),
                        isConfirmField: true,
                      ),
                      if (!_passwordsMatch)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 2,
                            left: 4,
                            bottom: 10,
                          ),
                          child: Text(
                            'Passwords do not match',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: _pickProfilePicture,
                            child: Text(
                              _profilePictureFile != null
                                  ? 'Change Picture'
                                  : 'Add Picture',
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_profilePictureFile != null)
                            CircleAvatar(
                              radius: 32,
                              backgroundImage: FileImage(_profilePictureFile!),
                            )
                          else
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: Colors.grey.shade300,
                              child: const Icon(
                                Icons.person,
                                size: 32,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                      if (_isSpecialTitle &&
                          _hasError['profile_picture'] == true)
                        Padding(
                          padding: const EdgeInsets.only(top: 2, left: 4),
                          child: Text(
                            'Profile picture is required.',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      // Signature UI elements removed
                      const SizedBox(height: 50),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRed,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child:
                            _isLoading
                                ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Text('SAVE CHANGES'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    bool isRequired, {
    TextInputType keyboardType = TextInputType.text,
    required String fieldKey,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(128),
              border:
                  _hasError[fieldKey] == true
                      ? Border.all(color: Colors.red, width: 1.0)
                      : null,
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
                hintStyle: const TextStyle(color: Colors.white70, fontSize: 11),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                errorStyle: const TextStyle(
                  height: 0,
                  fontSize: 0,
                  color: Colors.transparent,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  setState(() => _hasError[fieldKey] = true);
                  return '';
                }
                setState(() => _hasError[fieldKey] = false);
                return null;
              },
              onChanged: (_) {
                if (_hasError[fieldKey] == true) {
                  setState(() => _hasError[fieldKey] = false);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    List<Map<String, String>> options,
    String? value,
    ValueChanged<String?> onChanged, {
    required String fieldKey,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDropdown<Map<String, String>>(
            hint: label,
            value:
                value == null
                    ? null
                    : options.firstWhere(
                      (opt) => opt['value'] == value,
                      orElse: () => options[0],
                    ),
            items: options,
            onChanged: (selected) => onChanged(selected?['value']),
            itemAsString: (item) => item['display'] ?? '',
            isRequired: isRequired,
            hasError: _hasError[fieldKey] == true,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String fieldKey,
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback toggleObscure,
    required bool isConfirmField,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(128),
              border:
                  (_hasError[fieldKey] == true ||
                          (isConfirmField && !_passwordsMatch))
                      ? Border.all(color: Colors.red, width: 1.0)
                      : null,
            ),
            child: TextFormField(
              controller: controller,
              obscureText: obscure,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
                hintStyle: const TextStyle(color: Colors.white70, fontSize: 11),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white70,
                    size: 18,
                  ),
                  onPressed: toggleObscure,
                ),
                errorStyle: const TextStyle(
                  height: 0,
                  fontSize: 0,
                  color: Colors.transparent,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  setState(() => _hasError[fieldKey] = true);
                  return '';
                }

                if (!isConfirmField && value.length < 6) {
                  setState(() => _hasError[fieldKey] = true);
                  return '';
                }

                if (isConfirmField && value != _passwordController.text) {
                  setState(() {
                    _passwordsMatch = false;
                    _hasError[fieldKey] = true;
                  });
                  return '';
                }

                setState(() {
                  _hasError[fieldKey] = false;
                  if (isConfirmField) {
                    _passwordsMatch = true;
                  }
                });
                return null;
              },
              onChanged: (value) {
                if (_hasError[fieldKey] == true) {
                  setState(() => _hasError[fieldKey] = false);
                }

                // Real-time password match validation
                if (isConfirmField) {
                  setState(() {
                    _passwordsMatch = value == _passwordController.text;
                  });
                } else if (_confirmPasswordController.text.isNotEmpty) {
                  // Update match status when main password changes
                  setState(() {
                    _passwordsMatch = value == _confirmPasswordController.text;
                  });
                }
              },
            ),
          ),
          if (_hasError[fieldKey] == true && !isConfirmField)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4),
              child: Text(
                'Password is required and must be at least 6 characters.',
                style: const TextStyle(color: Colors.red, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}
