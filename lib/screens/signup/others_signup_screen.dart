import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
// import 'package:mea_mobile/widgets/custom_dropdown.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/error_message.dart';
// import 'package:image_picker/image_picker.dart';
// Signature package removed
// import 'dart:io';
// import 'dart:typed_data';

// Feature flag to control whether to skip payment and register directly
// Set to true to enable direct registration without payment
// Set to false to use the regular payment flow
const bool kSkipPaymentForOthersSignup = true;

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
  // Staff number field removed as requested
  final _fullNameController = TextEditingController();
  // Title field removed - using static value 'regular' instead
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  // Username field removed as requested
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Password match state
  bool _passwordsMatch = true;

  // Error state tracking
  final Map<String, bool> _hasError = {};

  // Dropdown values
  // Blood type field removed

  // Map<String, String>? _selectedGender;

  // Profile picture
  // File? _profilePictureFile;
  // String? _profilePicturePath;

  // Signature removed

  @override
  void dispose() {
    // Staff number controller disposal removed
    _fullNameController.dispose();
    // Title controller removed
    _addressController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    // Signature controller dispose removed
    // Username controller removed
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Title field removed - using static value 'regular' instead

  // We don't need the helper methods for blood type and gender
  // since we're using the Map<String, String> directly in the dropdowns

  // Validate all dropdowns
  bool _validateDropdowns() {
    bool isValid = true;
    // setState(() {
    //   // Gender validation
    //   if (_selectedGender == null) {
    //     _hasError['gender'] = true;
    //     isValid = false;
    //   } else {
    //     _hasError['gender'] = false;
    //   }

    //   // Profile Picture validation (now optional)
    //   if (_profilePicturePath == null) {
    //     // No validation error for missing profile picture
    //     _hasError['profilePicture'] = false;
    //   } else {
    //     _hasError['profilePicture'] = false;
    //   }

    //   // Signature validation removed
    // });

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
                                'Create your account',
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

                          const SizedBox(height: 20),

                          // Form
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // Profile Picture Row
                                // Row(
                                //   children: [
                                //     // Profile Picture
                                //     Expanded(
                                //       child: InkWell(
                                //         onTap: _pickImage,
                                //         child: Container(
                                //           height:
                                //               50, // Match other input heights
                                //           decoration: BoxDecoration(
                                //             color: Colors.black.withAlpha(128),
                                //             border:
                                //                 _hasError['profilePicture'] ==
                                //                         true
                                //                     ? Border.all(
                                //                       color: Colors.red,
                                //                       width: 1.0,
                                //                     )
                                //                     : null,
                                //           ),
                                //           child: Row(
                                //             children: [
                                //               if (_profilePictureFile !=
                                //                   null) ...[
                                //                 // Show selected image preview
                                //                 Container(
                                //                   width: 40,
                                //                   height: 40,
                                //                   margin: const EdgeInsets.only(
                                //                     left: 5,
                                //                   ),
                                //                   decoration: BoxDecoration(
                                //                     shape: BoxShape.circle,
                                //                     image: DecorationImage(
                                //                       image: FileImage(
                                //                         _profilePictureFile!,
                                //                       ),
                                //                       fit: BoxFit.cover,
                                //                     ),
                                //                   ),
                                //                 ),
                                //                 const SizedBox(width: 8),
                                //               ],
                                //               Expanded(
                                //                 child: Padding(
                                //                   padding:
                                //                       const EdgeInsets.symmetric(
                                //                         horizontal: 16,
                                //                       ),
                                //                   child: Text(
                                //                     _profilePictureFile != null
                                //                         ? 'Change'
                                //                         : 'Profile Picture',
                                //                     style: GoogleFonts.poppins(
                                //                       fontSize: 14,
                                //                       color: Colors.white70,
                                //                     ),
                                //                     overflow:
                                //                         TextOverflow.ellipsis,
                                //                   ),
                                //                 ),
                                //               ),
                                //             ],
                                //           ),
                                //         ),
                                //       ),
                                //     ),
                                //   ],
                                // ),

                                // const SizedBox(height: 8),

                                // Full Name
                                _buildTextField(
                                  controller: _fullNameController,
                                  label: 'Full Name',
                                  isRequired: true,
                                ),

                                const SizedBox(height: 8),

                                // Title field removed - using static value 'regular'
                                const SizedBox(height: 8),

                                // Row: Gender
                                // Row(
                                //   children: [
                                //     // Gender dropdown
                                //     Expanded(
                                //       child: CustomDropdown<
                                //         Map<String, String>
                                //       >(
                                //         hint: '*Gender',
                                //         value: _selectedGender,
                                //         items: [
                                //           {'display': 'Male', 'value': 'male'},
                                //           {
                                //             'display': 'Female',
                                //             'value': 'female',
                                //           },
                                //           {
                                //             'display': 'Other',
                                //             'value': 'other',
                                //           },
                                //         ],
                                //         hasError: _hasError['gender'] == true,
                                //         isRequired: true,
                                //         itemAsString:
                                //             (item) => item['display']!,
                                //         onChanged: (value) {
                                //           setState(() {
                                //             _selectedGender = value;
                                //             _hasError['gender'] = value == null;
                                //           });
                                //         },
                                //       ),
                                //     ),
                                //   ],
                                // ),

                                // const SizedBox(height: 8),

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

                                // const SizedBox(height: 8),

                                // const SizedBox(height: 8),

                                // Username field removed as requested
                                const SizedBox(height: 10),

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

                                const SizedBox(height: 8),

                                // Confirm Password
                                _buildPasswordField(
                                  controller: _confirmPasswordController,
                                  label: 'Confirm Password',
                                  isRequired: true,
                                  confirmPasswordController: _passwordController,
                                ),

                                // Password match error message
                                if (!_passwordsMatch)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 4,
                                      left: 8,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Passwords do not match',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.red,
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
                                      'REGISTER',
                                      style: GoogleFonts.poppins(
                                        fontSize: 20,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 50),

                                // Have an account? Sign in text
                                RichText(
                                  text: TextSpan(
                                    text: "Already have an account? ",
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Sign in',
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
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
      
      // Check if passwords match
      _passwordsMatch = _passwordController.text == _confirmPasswordController.text;
    });
    
    // Return early if passwords don't match
    if (!_passwordsMatch) {
      return;
    }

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
      // final Uint8List profilePictureBytes =
      //     await _profilePictureFile!.readAsBytes();

      // Check if widget is still mounted before proceeding
      if (!mounted) return;

      if (kSkipPaymentForOthersSignup) {
        // DIRECT REGISTRATION PATH (Skip Payment)
        // Register user using auth service
        final authService = AuthService();
        await authService.registerCabinCrew(
          name: _fullNameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
          staffNumber:
              '', // Empty string as staff number is no longer collected
          username:
              _emailController
                  .text, // Using email as username since username field was removed
          mobile: _mobileController.text,
          address: _addressController.text,
          //profilePicture: profilePictureBytes,
          signature:
              null, // Signature field removed but passing null as it's required
          //gender: _selectedGender?['value'],
          // Blood type field removed
          title:
              'regular', // Using static value 'regular' instead of title dropdown
        );

        // Check if widget is still mounted before proceeding
        if (!mounted) return;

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
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/home', (route) => false);
      } else {
        // PAYMENT FLOW PATH
        // Check if widget is still mounted before proceeding
        if (!mounted) return;

        // Close loading dialog before navigating to payment
        LoadingDialog.hide(context);

        // Store user data to use after payment
        final userData = {
          'name': _fullNameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
          'mobile': _mobileController.text,
          'address': _addressController.text,
          // 'gender': _selectedGender?['value'],
          'title':
              'regular', // Using static value 'regular' instead of title dropdown
          // Add any other required fields
        };

        // Check if widget is still mounted before proceeding
        if (!mounted) return;

        // Navigate to payment screen with user data
        // Replace '/payment' with your actual payment route
        final paymentResult = await Navigator.of(
          context,
        ).pushNamed('/payment', arguments: userData);

        // Check if widget is still mounted before proceeding
        if (!mounted) return;

        // Check if payment was successful
        if (paymentResult == true) {
          // Payment successful, proceed with registration
          LoadingDialog.show(context, message: 'Completing registration...');

          // Register user using auth service
          final authService = AuthService();
          await authService.registerCabinCrew(
            name: _fullNameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            staffNumber: '',
            username: _emailController.text,
            mobile: _mobileController.text,
            address: _addressController.text,
            // profilePicture: profilePictureBytes,
            signature: null,
            // gender: _selectedGender?['value'],
            title:
                'regular', // Using static value 'regular' instead of title dropdown
          );

          // Check if widget is still mounted before proceeding
          if (!mounted) return;

          // Close loading dialog
          LoadingDialog.hide(context);

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration and payment successful!'),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate to home screen and remove all previous routes
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/home', (route) => false);
        } else {
          // Payment failed or was cancelled
          // Check if widget is still mounted before proceeding
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Payment was not completed. Registration cancelled.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      // Check if widget is still mounted before proceeding
      if (!mounted) return;

      // Close loading dialog
      LoadingDialog.hide(context);

      if (e is ApiException) {
        // Handle validation errors
        if (e.isValidationError) {
          final errors = e.validationErrors;

          // For debugging
          debugPrint('Validation errors: $errors');

          // Update UI with validation errors
          setState(() {
            _validationErrors = errors;

            // Mark fields with errors
            if (errors.containsKey('email')) {
              _hasError['email'] = true;
            }
            // Username validation removed
            // Staff number validation removed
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
          // Check if widget is still mounted before proceeding
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.message), backgroundColor: Colors.red),
            );
          }
        }
      } else {
        // Show unexpected error
        // Check if widget is still mounted before proceeding
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('An unexpected error occurred. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // Image picker function
  // Future<void> _pickImage() async {
  //   try {
  //     final ImagePicker picker = ImagePicker();
  //     final XFile? image = await picker.pickImage(source: ImageSource.gallery);

  //     // Check if widget is still mounted before proceeding
  //     if (!mounted) return;

  //     // if (image != null) {
  //     //   setState(() {
  //     //     _profilePictureFile = File(image.path);
  //     //     _profilePicturePath = image.name;
  //     //     _hasError['profilePicture'] = false;
  //     //   });
  //     // }
  //   } catch (e) {
  //     // Check if widget is still mounted before proceeding
  //     if (!mounted) return;

  //     // Handle any errors
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
  //   }
  // }

  // Signature pad dialog method removed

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
            (_hasError[fieldKey] == true || (isConfirmPassword && !_passwordsMatch))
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
          
          // Password match validation for confirm password field
          if (isConfirmPassword && confirmPasswordController != null && 
              value != confirmPasswordController.text) {
            setState(() {
              _passwordsMatch = false;
              _hasError[fieldKey] = true;
            });
            return '';
          }

          setState(() {
            _hasError[fieldKey] = false;
            if (isConfirmPassword) {
              _passwordsMatch = true;
            }
          });
          return null;
        },
        onChanged: (value) {
          if (_hasError[fieldKey] == true) {
            setState(() {
              _hasError[fieldKey] = false;
            });
          }
          
          // Real-time password match validation
          if (isConfirmPassword && confirmPasswordController != null) {
            setState(() {
              _passwordsMatch = value == confirmPasswordController.text;
            });
          } else if (!isConfirmPassword && _confirmPasswordController.text.isNotEmpty) {
            // Update match status when main password changes
            setState(() {
              _passwordsMatch = value == _confirmPasswordController.text;
            });
          }
        },
      ),
    );
  }
}
