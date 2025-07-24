import 'dart:io';
// import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mea_mobile/constants/app_constants.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/error_message.dart';
import 'package:signature/signature.dart';
import 'package:shimmer/shimmer.dart';
// import 'package:mea_mobile/testing/fcm_token_tester.dart';
import 'package:flutter/foundation.dart';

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
  Map<String, List<String>>? _validationErrors;

  // Dropdown values
  String? _selectedBloodType;
  String? _selectedGender;
  String? _selectedUserType;
  String? _selectedUserPosition;

  // Profile picture
  File? _profilePictureFile;
  String? _profilePictureUrl;

  // Signature
  Uint8List? _signatureImage;
  String? _signatureUrl;
  bool _hasSignature = false;
  bool _signatureChanged = false;

  // Password visibility
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  bool _isLoading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // Test FCM token refresh (available in debug mode only)
  // Widget _buildFcmTestButton() {
  //   if (!kDebugMode) {
  //     return const SizedBox.shrink();
  //   }

  //   return Padding(
  //     padding: const EdgeInsets.only(top: 16.0),
  //     child: ElevatedButton.icon(
  //       onPressed: () => FcmTokenTester.showTestDialog(context),
  //       icon: const Icon(Icons.settings_remote),
  //       label: Text(
  //         'Test FCM Token Refresh',
  //         style: GoogleFonts.poppins(fontSize: 14),
  //       ),
  //       style: ElevatedButton.styleFrom(
  //         foregroundColor: Colors.white,
  //         backgroundColor: Colors.blue,
  //         minimumSize: const Size(200, 45),
  //       ),
  //     ),
  //   );
  // }

  @override
  void dispose() {
    _staffNumberController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get user profile from API
      final response = await _authService.getUserProfile();

      // Check if widget is still mounted before calling setState
      if (!mounted) return;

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

        // Debug print for user type
        debugPrint(
          'User type from API: ${_user?.userType?.name ?? _user?.userTypeString}',
        );

        // Set user type and ensure it matches one of the available options
        if (_user?.userType?.name != null || _user?.userTypeString != null) {
          _selectedUserType = _user?.userType?.name ?? _user?.userTypeString;

          // Check if the type exists in our options
          final typeExists = userTypeOptions.any(
            (option) => option['value'] == _selectedUserType,
          );

          debugPrint('User type exists in options: $typeExists');

          if (!typeExists && _selectedUserType != null) {
            // If not found, try to find a case-insensitive match
            bool foundMatch = false;
            for (final option in userTypeOptions) {
              if (option['value']!.toLowerCase() ==
                  _selectedUserType!.toLowerCase()) {
                _selectedUserType = option['value'];
                debugPrint(
                  'Found case-insensitive match for user type: ${option['value']}',
                );
                foundMatch = true;
                break;
              }
            }

            // If still no match, set to null to avoid dropdown errors
            if (!foundMatch) {
              debugPrint(
                'No match found for user type: $_selectedUserType, setting to null',
              );
              _selectedUserType = null;
            }
          }
        }

        // Debug print for user position
        debugPrint('User position from API: ${_user?.userPosition}');

        // Set user position and ensure it matches one of the available options
        if (_user?.userPosition != null) {
          _selectedUserPosition = _user!.userPosition;

          // Check if the position exists in our options
          final positionExists = userPositionOptions.any(
            (option) => option['value'] == _selectedUserPosition,
          );

          debugPrint('Position exists in options: $positionExists');

          if (!positionExists) {
            // If not found, try to find a case-insensitive match
            bool foundMatch = false;
            for (final option in userPositionOptions) {
              if (option['value']!.toLowerCase() ==
                  _selectedUserPosition!.toLowerCase()) {
                _selectedUserPosition = option['value'];
                debugPrint('Found case-insensitive match: ${option['value']}');
                foundMatch = true;
                break;
              }
            }

            // If still no match, set to null to avoid dropdown errors
            if (!foundMatch) {
              debugPrint(
                'No match found for user position: $_selectedUserPosition, setting to null',
              );
              _selectedUserPosition = null;
            }
          }
        }

        // Set profile picture URL
        _profilePictureUrl = _user?.profilePictureUrl;

        // Set signature URL
        _signatureUrl = _user?.signatureUrl;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load profile: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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
        SizedBox(height: 24),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.meaRed,
          ),
        ),
        const Divider(color: Colors.grey),
        SizedBox(height: 8),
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
          errorStyle: TextStyle(height: 0),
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

  // Reusable dropdown widget for gender and blood type
  // Widget _buildDropdown({
  //   required String label,
  //   required String errorKey,
  //   required String? selectedValue,
  //   required List<Map<String, String>> options,
  //   required Function(String) onSelect,
  //   required Map<String, String> displayMap,
  // }) {
  //   return Container(
  //     margin: const EdgeInsets.only(bottom: 12),
  //     decoration: BoxDecoration(
  //       color: Colors.grey.withAlpha(30),
  //       borderRadius: BorderRadius.zero,
  //       border:
  //           _hasError[errorKey] == true
  //               ? Border.all(color: Colors.red, width: 1.0)
  //               : Border.all(color: Colors.grey.withAlpha(80), width: 1.0),
  //     ),
  //     child: InkWell(
  //       onTap: () {
  //         // Show bottom sheet for selection
  //         showModalBottomSheet(
  //           context: context,
  //           backgroundColor: Colors.transparent,
  //           isScrollControlled: true,
  //           builder: (context) {
  //             return Container(
  //               height:
  //                   MediaQuery.of(context).size.height *
  //                   (options.length > 5 ? 0.7 : 0.5),
  //               decoration: const BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.only(
  //                   topLeft: Radius.circular(20),
  //                   topRight: Radius.circular(20),
  //                 ),
  //               ),
  //               child: Column(
  //                 children: [
  //                   // Handle bar
  //                   Container(
  //                     margin: const EdgeInsets.only(top: 10),
  //                     width: 40,
  //                     height: 4,
  //                     decoration: BoxDecoration(
  //                       color: Colors.black.withAlpha(51),
  //                       borderRadius: BorderRadius.circular(2),
  //                     ),
  //                   ),

  //                   // Title and close button
  //                   Padding(
  //                     padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
  //                     child: Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         Text(
  //                           'Select $label',
  //                           style: GoogleFonts.poppins(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.normal,
  //                             color: Colors.black,
  //                           ),
  //                         ),
  //                         GestureDetector(
  //                           onTap: () => Navigator.of(context).pop(),
  //                           child: Container(
  //                             width: 36,
  //                             height: 36,
  //                             decoration: BoxDecoration(
  //                               color: Colors.transparent,
  //                               shape: BoxShape.circle,
  //                               border: Border.all(
  //                                 color: AppTheme.meaRed,
  //                                 width: 1.0,
  //                               ),
  //                             ),
  //                             child: const Icon(
  //                               Icons.close,
  //                               color: AppTheme.meaRed,
  //                               size: 20,
  //                             ),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),

  //                   // List of options
  //                   Expanded(
  //                     child: ListView.builder(
  //                       itemCount: options.length,
  //                       itemBuilder: (context, index) {
  //                         final item = options[index];
  //                         final bool isSelected =
  //                             selectedValue == item['value'];

  //                         return InkWell(
  //                           onTap: () {
  //                             onSelect(item['value']!);
  //                             Navigator.of(context).pop();
  //                           },
  //                           child: Container(
  //                             padding: const EdgeInsets.symmetric(
  //                               horizontal: 16,
  //                               vertical: 12,
  //                             ),
  //                             decoration: BoxDecoration(
  //                               color:
  //                                   isSelected
  //                                       ? AppTheme.meaRedOpacity10
  //                                       : Colors.transparent,
  //                               border: Border(
  //                                 bottom: BorderSide(
  //                                   color: Color.fromRGBO(158, 158, 158, 0.3),
  //                                   width: 1,
  //                                 ),
  //                               ),
  //                             ),
  //                             child: Row(
  //                               children: [
  //                                 Expanded(
  //                                   child: Text(
  //                                     item['display']!,
  //                                     style: GoogleFonts.poppins(
  //                                       fontSize: 16,
  //                                       color: Colors.black87,
  //                                       fontWeight:
  //                                           isSelected
  //                                               ? FontWeight.w600
  //                                               : FontWeight.normal,
  //                                     ),
  //                                   ),
  //                                 ),
  //                                 if (isSelected)
  //                                   const Icon(
  //                                     Icons.check,
  //                                     color: AppTheme.meaRed,
  //                                     size: 20,
  //                                   ),
  //                               ],
  //                             ),
  //                           ),
  //                         );
  //                       },
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         );
  //       },
  //       child: TextFormField(
  //         readOnly: true,
  //         enabled: false,
  //         style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
  //         decoration: InputDecoration(
  //           labelText: label,
  //           labelStyle: GoogleFonts.poppins(
  //             color: Colors.black54,
  //             fontSize: 14,
  //           ),
  //           border: InputBorder.none,
  //           contentPadding: const EdgeInsets.symmetric(
  //             horizontal: 16,
  //             vertical: 8,
  //           ),
  //           suffixIcon: const Icon(
  //             Icons.arrow_drop_down,
  //             color: Colors.black54,
  //           ),
  //           errorStyle: TextStyle(height: 0),
  //         ),
  //         controller: TextEditingController(
  //           text: selectedValue != null ? displayMap[selectedValue] ?? '' : '',
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // Show a loading overlay with shimmer effect for form submission
  void _showLoadingOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Shimmer loading effect
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Updating Profile...',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build shimmer loading effect for initial page load
  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile picture shimmer
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(width: 120, height: 20, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section header
            Container(width: 180, height: 24, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 1, color: Colors.white),
            const SizedBox(height: 16),

            // Form fields (2x2 grid)
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 50,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 50,
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            // Full width field
            Container(
              height: 50,
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
            ),

            // Another section
            const SizedBox(height: 24),
            Container(width: 180, height: 24, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 1, color: Colors.white),
            const SizedBox(height: 16),

            // Signature area
            Container(
              height: 200,
              margin: const EdgeInsets.only(bottom: 16),
              color: Colors.white,
            ),

            // Submit button
            Center(
              child: Container(
                width: 200,
                height: 50,
                margin: const EdgeInsets.only(top: 24),
                color: Colors.white,
              ),
            ),
          ],
        ),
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
              ? _buildShimmerLoading()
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
                              SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _pickProfilePicture,
                                icon: const Icon(Icons.photo_library),
                                label: Text('Change Photo'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.meaBlue,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Personal Information Section
                        _buildSectionHeader('Personal Information'),

                        // Staff Number (only for non-regular users) & Full Name field
                        if (_user?.userTypeString != 'regular' &&
                            _user?.userType?.name != 'regular')
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: _staffNumberController,
                                  label: 'Staff Number',
                                  isRequired: false,
                                  errorKey: 'staffNumber',
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  controller: _nameController,
                                  label: 'Full Name',
                                  isRequired: true,
                                  errorKey: 'name',
                                ),
                              ),
                            ],
                          )
                        else
                          // Regular users only see Full Name field
                          _buildTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            isRequired: true,
                            errorKey: 'name',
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
                            SizedBox(width: 12),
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

                        // User Type dropdown - Only show if user is not 'regular' type
                        if (_user?.userTypeString != 'regular' &&
                            _user?.userType?.name != 'regular')
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.withAlpha(30),
                              borderRadius: BorderRadius.zero,
                              border:
                                  _hasError['userType'] == true
                                      ? Border.all(
                                        color: Colors.red,
                                        width: 1.0,
                                      )
                                      : Border.all(
                                        color: Colors.grey.withAlpha(80),
                                        width: 1.0,
                                      ),
                            ),
                            child: DropdownButtonFormField<String>(
                              value: _selectedUserType,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Title',
                                labelStyle: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                errorStyle: const TextStyle(height: 0),
                              ),
                              items:
                                  userTypeOptions.map((option) {
                                    return DropdownMenuItem<String>(
                                      value: option['value'],
                                      child: Text(
                                        option['display']!,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedUserType = value;
                                  _hasError['userType'] = false;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  setState(() {
                                    _hasError['userType'] = true;
                                  });
                                  return '';
                                }
                                setState(() {
                                  _hasError['userType'] = false;
                                });
                                return null;
                              },
                            ),
                          ),

                        // User Position dropdown - Only show if user is not 'regular' type
                        if (_user?.userTypeString != 'regular' &&
                            _user?.userType?.name != 'regular')
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.withAlpha(30),
                              borderRadius: BorderRadius.zero,
                              border:
                                  _hasError['userPosition'] == true
                                      ? Border.all(
                                        color: Colors.red,
                                        width: 1.0,
                                      )
                                      : Border.all(
                                        color: Colors.grey.withAlpha(80),
                                        width: 1.0,
                                      ),
                            ),
                            child: DropdownButtonFormField<String>(
                              value: _selectedUserPosition,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Position',
                                labelStyle: GoogleFonts.poppins(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                errorStyle: const TextStyle(height: 0),
                              ),
                              items:
                                  userPositionOptions.map((option) {
                                    return DropdownMenuItem<String>(
                                      value: option['value'],
                                      child: Text(
                                        option['display']!,
                                        style: GoogleFonts.poppins(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedUserPosition = value;
                                  _hasError['userPosition'] = false;
                                });
                              },
                              validator: (value) {
                                return null; // Not required
                              },
                            ),
                          ),

                        // Gender & Blood Type fields removed
                        // These fields are kept in the state but removed from the UI
                        // The existing values will be maintained when updating the profile

                        // Title dropdown removed
                        // The field is kept in the state but removed from the UI
                        // The existing value will be maintained when updating the profile

                        // Password Section
                        _buildSectionHeader('Change Password'),

                        // Password field
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withAlpha(30),
                            borderRadius: BorderRadius.zero,
                            border:
                                _hasError['password'] == true
                                    ? Border.all(color: Colors.red, width: 1.0)
                                    : Border.all(
                                      color: Colors.grey.withAlpha(80),
                                      width: 1.0,
                                    ),
                          ),
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: GoogleFonts.poppins(
                              color: Colors.black87,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              labelText: 'New Password',
                              labelStyle: GoogleFonts.poppins(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.black54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              errorStyle: TextStyle(height: 0),
                            ),
                            validator: (value) {
                              if (value != null &&
                                  value.isNotEmpty &&
                                  value.length < 6) {
                                setState(() {
                                  _hasError['password'] = true;
                                });
                                return '';
                              }
                              setState(() {
                                _hasError['password'] = false;
                              });
                              return null;
                            },
                          ),
                        ),

                        // Confirm Password field
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withAlpha(30),
                            borderRadius: BorderRadius.zero,
                            border:
                                _hasError['confirm_password'] == true
                                    ? Border.all(color: Colors.red, width: 1.0)
                                    : Border.all(
                                      color: Colors.grey.withAlpha(80),
                                      width: 1.0,
                                    ),
                          ),
                          child: TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            style: GoogleFonts.poppins(
                              color: Colors.black87,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Confirm Password',
                              labelStyle: GoogleFonts.poppins(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.black54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                              errorStyle: TextStyle(height: 0),
                            ),
                            validator: (value) {
                              if (_passwordController.text.isNotEmpty &&
                                  value != _passwordController.text) {
                                setState(() {
                                  _hasError['confirm_password'] = true;
                                });
                                return '';
                              }
                              setState(() {
                                _hasError['confirm_password'] = false;
                              });
                              return null;
                            },
                          ),
                        ),

                        // Signature Section - Only show if user is not 'regular' type
                        if (_user?.userTypeString != 'regular' &&
                            _user?.userType?.name != 'regular') ...[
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
                                        if (loadingProgress == null)
                                          return child;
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
                                        label: Text('Clear'),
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
                                          label: Text('Save'),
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
                        ],

                        const SizedBox(height: 24),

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

                        SizedBox(height: 24),

                        // Save Button
                        Center(
                          child: ElevatedButton(
                            onPressed:
                                _isLoading
                                    ? null
                                    : () async {
                                      // Validate form
                                      if (_formKey.currentState!.validate()) {
                                        // Show loading overlay
                                        _showLoadingOverlay();
                                        try {
                                          // Loading overlay is already shown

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
                                            'User Position: $_selectedUserPosition',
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
                                                staffNumber:
                                                    _user?.userTypeString !=
                                                                'regular' &&
                                                            _user
                                                                    ?.userType
                                                                    ?.name !=
                                                                'regular'
                                                        ? _staffNumberController
                                                                .text
                                                                .isEmpty
                                                            ? null
                                                            : _staffNumberController
                                                                .text
                                                        : null,
                                                address:
                                                    _addressController.text,
                                                gender: _selectedGender,
                                                bloodType: _selectedBloodType,
                                                userType: _selectedUserType,
                                                userPosition:
                                                    _selectedUserPosition,
                                                password:
                                                    _passwordController
                                                            .text
                                                            .isNotEmpty
                                                        ? _passwordController
                                                            .text
                                                        : null,
                                                passwordConfirmation:
                                                    _passwordController
                                                            .text
                                                            .isNotEmpty
                                                        ? _confirmPasswordController
                                                            .text
                                                        : null,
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

                                          // Get the latest user data from the server
                                          try {
                                            debugPrint(
                                              'PROFILE UPDATE: Starting profile refresh process',
                                            );

                                            // Use refreshToken to get the latest user data
                                            await _authService.refreshToken();
                                            final refreshedUser =
                                                await _authService
                                                    .getCurrentUser();

                                            // Handle possible null user
                                            if (refreshedUser == null) {
                                              throw Exception(
                                                'Failed to refresh user data',
                                              );
                                            }

                                            debugPrint(
                                              'PROFILE UPDATE: Profile refreshed from server: ${refreshedUser.name}',
                                            );
                                            debugPrint(
                                              'PROFILE UPDATE: New profile picture URL: ${refreshedUser.profilePictureUrl ?? "none"}',
                                            );

                                            // Only refresh profile picture if it was changed
                                            final bool profilePictureChanged =
                                                _profilePictureFile != null;

                                            // Update the local user data immediately
                                            setState(() {
                                              _user = refreshedUser;

                                              // Update profile picture URL if it was changed
                                              if (profilePictureChanged) {
                                                debugPrint(
                                                  'PROFILE UPDATE: Updating local profile picture URL',
                                                );
                                                _profilePictureUrl =
                                                    refreshedUser
                                                        .profilePictureUrl;
                                                _profilePictureFile =
                                                    null; // Clear the file reference
                                              }

                                              // Update signature URL if it was changed
                                              if (_signatureChanged &&
                                                  _hasSignature) {
                                                _signatureUrl =
                                                    refreshedUser
                                                        .signatureUrl; // Safe because we checked for null user
                                                _signatureChanged =
                                                    false; // Reset the change flag
                                              }
                                            });

                                            // If profile picture was changed, refresh it in the background
                                            if (profilePictureChanged) {
                                              // Use a microtask to run this in the background after current execution
                                              Future.microtask(() async {
                                                debugPrint(
                                                  'PROFILE UPDATE: Attempting to refresh profile picture cache in background',
                                                );
                                                final refreshSuccess =
                                                    await _authService
                                                        .refreshProfilePicture();
                                                debugPrint(
                                                  'PROFILE UPDATE: Background profile picture refresh ${refreshSuccess ? 'successful' : 'failed'}',
                                                );
                                              });
                                            }
                                          } catch (refreshError) {
                                            debugPrint(
                                              'Error refreshing profile: $refreshError',
                                            );
                                            // Continue with the flow even if refresh fails
                                          }

                                          // Store BuildContext in a local variable OUTSIDE the mounted check
                                          final navigatorContext = context;

                                          if (mounted) {
                                            // No success snackbar, just a short delay before navigation
                                            await Future.delayed(
                                              const Duration(milliseconds: 300),
                                            );
                                            if (mounted) {
                                              debugPrint(
                                                'NAVIGATION: Navigating to Shell Screen with Account tab selected',
                                              );
                                              try {
                                                // Navigate to the ShellScreen with the account tab selected (index 4)
                                                Navigator.of(
                                                  navigatorContext,
                                                  rootNavigator: true,
                                                ).pushReplacementNamed(
                                                  '/home',
                                                  arguments: {
                                                    'initialTabIndex': 4,
                                                  },
                                                );
                                                debugPrint(
                                                  'NAVIGATION: Successfully navigated to Shell Screen with Account tab',
                                                );
                                              } catch (navError) {
                                                debugPrint(
                                                  'NAVIGATION: Error navigating to Shell Screen: $navError',
                                                );

                                                // Try fallback approaches
                                                try {
                                                  // Try regular pop as fallback
                                                  debugPrint(
                                                    'NAVIGATION: Trying fallback with regular pop',
                                                  );
                                                  Navigator.of(
                                                    navigatorContext,
                                                  ).pop();
                                                } catch (fallbackError) {
                                                  debugPrint(
                                                    'NAVIGATION: All navigation attempts failed: $fallbackError',
                                                  );
                                                }
                                              }
                                            }
                                          }
                                        } catch (e) {
                                          // Store BuildContext for error handling
                                          final errorContext = context;

                                          // Hide loading overlay
                                          if (mounted) {
                                            Navigator.of(
                                              errorContext,
                                            ).pop(); // Remove loading overlay
                                          }

                                          debugPrint(
                                            'Error updating profile: $e',
                                          );

                                          if (e.toString().contains(
                                            'Exception:',
                                          )) {
                                            // Handle validation errors
                                            try {
                                              // Extract the error content from the Exception
                                              String errorString = e.toString();
                                              if (errorString.startsWith(
                                                'Exception: ',
                                              )) {
                                                errorString = errorString
                                                    .substring(
                                                      'Exception: '.length,
                                                    );
                                              }

                                              debugPrint(
                                                'Attempting to parse error string: $errorString',
                                              );

                                              try {
                                                // Try to parse as JSON first
                                                Map<String, List<String>>
                                                validationErrors = {};
                                                Map<String, bool> fieldErrors =
                                                    {};

                                                // Check if the error string contains JSON-like structure
                                                if (errorString.contains('{') &&
                                                    errorString.contains('}')) {
                                                  // Extract the JSON part
                                                  final jsonStart = errorString
                                                      .indexOf('{');
                                                  final jsonEnd =
                                                      errorString.lastIndexOf(
                                                        '}',
                                                      ) +
                                                      1;
                                                  final jsonString = errorString
                                                      .substring(
                                                        jsonStart,
                                                        jsonEnd,
                                                      );

                                                  debugPrint(
                                                    'Extracted JSON string: $jsonString',
                                                  );

                                                  // Replace single quotes with double quotes for proper JSON parsing
                                                  final String
                                                  properJsonString = jsonString
                                                      .replaceAll("'", '"');
                                                  debugPrint(
                                                    'Formatted JSON string: $properJsonString',
                                                  );

                                                  try {
                                                    // Parse the JSON error
                                                    final Map<String, dynamic>
                                                    errorMap = jsonDecode(
                                                      properJsonString,
                                                    );

                                                    // Check if there's an errors field in the response
                                                    final Map<String, dynamic>
                                                    validationErrorMap =
                                                        errorMap.containsKey(
                                                              'errors',
                                                            )
                                                            ? errorMap['errors']
                                                                as Map<
                                                                  String,
                                                                  dynamic
                                                                >
                                                            : errorMap;

                                                    debugPrint(
                                                      'Validation error map: $validationErrorMap',
                                                    );

                                                    // Set error flags for fields and collect validation messages
                                                    validationErrorMap.forEach((
                                                      key,
                                                      value,
                                                    ) {
                                                      fieldErrors[key] = true;
                                                      debugPrint(
                                                        'Setting error flag for field: $key',
                                                      );

                                                      // Collect validation messages
                                                      if (value is List) {
                                                        validationErrors[key] =
                                                            List<String>.from(
                                                              value.map(
                                                                (e) =>
                                                                    e.toString(),
                                                              ),
                                                            );
                                                      } else {
                                                        validationErrors[key] =
                                                            [value.toString()];
                                                      }
                                                    });
                                                  } catch (jsonError) {
                                                    // If JSON parsing fails, try manual parsing
                                                    debugPrint(
                                                      'JSON parsing failed, trying manual parsing: $jsonError',
                                                    );

                                                    // Manual parsing for the format {field: [error], field2: [error2]}
                                                    // This is a fallback for when JSON parsing fails
                                                    final RegExp
                                                    fieldPattern = RegExp(
                                                      r'([a-zA-Z_]+): \[(.*?)\]',
                                                    );
                                                    final matches = fieldPattern
                                                        .allMatches(jsonString);

                                                    for (final match
                                                        in matches) {
                                                      if (match.groupCount >=
                                                          2) {
                                                        final field = match
                                                            .group(1);
                                                        final errorMsg = match
                                                            .group(2);
                                                        if (field != null &&
                                                            errorMsg != null) {
                                                          fieldErrors[field] =
                                                              true;
                                                          validationErrors[field] =
                                                              [
                                                                errorMsg
                                                                    .replaceAll(
                                                                      '\'',
                                                                      '',
                                                                    ),
                                                              ];
                                                          debugPrint(
                                                            'Manually parsed error - Field: $field, Error: $errorMsg',
                                                          );
                                                        }
                                                      }
                                                    }
                                                  }
                                                }

                                                // If we have any validation errors, update the UI
                                                if (validationErrors
                                                    .isNotEmpty) {
                                                  // Update the UI
                                                  setState(() {
                                                    _hasError.clear();
                                                    _hasError.addAll(
                                                      fieldErrors,
                                                    );
                                                    _validationErrors =
                                                        validationErrors;
                                                    _isLoading = false;
                                                  });

                                                  debugPrint(
                                                    'Set validation errors: $_validationErrors',
                                                  );

                                                  // Scroll to the top to show validation errors
                                                  if (mounted) {
                                                    // Scroll to top after a short delay to ensure the UI is updated
                                                    Future.delayed(
                                                      const Duration(
                                                        milliseconds: 100,
                                                      ),
                                                      () {
                                                        if (mounted) {
                                                          Scrollable.ensureVisible(
                                                            _formKey
                                                                .currentContext!,
                                                            duration:
                                                                const Duration(
                                                                  milliseconds:
                                                                      300,
                                                                ),
                                                            alignment: 0.2,
                                                          );
                                                        }
                                                      },
                                                    );
                                                  }
                                                } else {
                                                  throw FormatException(
                                                    'Could not extract validation errors from: $errorString',
                                                  );
                                                }
                                              } catch (innerError) {
                                                debugPrint(
                                                  'Error in inner parsing: $innerError',
                                                );
                                                throw innerError;
                                              }
                                            } catch (parseError) {
                                              debugPrint(
                                                'Error parsing validation errors: $parseError',
                                              );
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Please check the form for errors',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                              setState(() {
                                                _isLoading = false;
                                              });
                                            }
                                          } else {
                                            // Handle other errors
                                            // Store BuildContext for error handling
                                            final scaffoldContext = context;

                                            if (mounted) {
                                              ScaffoldMessenger.of(
                                                scaffoldContext,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Failed to update profile: ${e.toString()}',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                            setState(() {
                                              _isLoading = false;
                                            });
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

                          // FCM token test button
                        ),
                        // _buildFcmTestButton(),
                        SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }
}
