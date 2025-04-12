import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/utils/app_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/error_message.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  
  bool _obscurePassword = true;
  bool _emailHasError = false;
  bool _passwordHasError = false;
  String? _errorMessage;

  // Login method
  Future<void> _login() async {
    // Reset error message
    setState(() {
      _errorMessage = null;
    });
    
    // Show loading dialog
    LoadingDialog.show(context);
    
    try {
      // Call login API
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);
      
      // Navigate to home screen on success
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);
      
      // Handle API errors
      setState(() {
        if (e is ApiException) {
          _errorMessage = e.message;
          
          // Handle validation errors
          if (e.isValidationError) {
            final errors = e.validationErrors;
            if (errors.containsKey('email')) {
              _emailHasError = true;
            }
            if (errors.containsKey('password')) {
              _passwordHasError = true;
            }
          }
        } else {
          _errorMessage = 'An unexpected error occurred. Please try again.';
        }
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
            fit: BoxFit.none,
            alignment: Alignment.topCenter,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(100),
          ), // 30% opacity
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

                          // Logo centered at the top
                          Center(
                            child: Image.asset(
                              AppAssets.logo,
                              width: 200,
                              height: 200,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Title
                          Text(
                            'Sign In',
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
                                'Enter your credentials to continue',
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

                          const SizedBox(height: 40),

                          // Form
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                // Email/Username field
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(128),
                                    border:
                                        _emailHasError
                                            ? Border.all(
                                              color: Colors.red,
                                              width: 1.0,
                                            )
                                            : null,
                                  ),
                                  child: TextFormField(
                                    controller: _emailController,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Username/Email',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: AppIcons.image(
                                          AppIcons.envelope,
                                          width: 24,
                                          height: 24,
                                        ),
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 16,
                                            horizontal: 16,
                                          ),
                                      errorStyle: const TextStyle(
                                        height: 0,
                                        fontSize: 0,
                                        color: Colors.transparent,
                                      ),
                                      // Remove all error borders from the TextField itself
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        setState(() {
                                          _emailHasError = true;
                                        });
                                        return '';
                                      }
                                      setState(() {
                                        _emailHasError = false;
                                      });
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if (_emailHasError) {
                                        setState(() {
                                          _emailHasError = false;
                                        });
                                      }
                                    },
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Password field
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(128),
                                    border:
                                        _passwordHasError
                                            ? Border.all(
                                              color: Colors.red,
                                              width: 1.0,
                                            )
                                            : null,
                                  ),
                                  child: TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Password',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: AppIcons.image(
                                          AppIcons.lock,
                                          width: 24,
                                          height: 24,
                                        ),
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: Colors.white70,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 16,
                                            horizontal: 16,
                                          ),
                                      errorStyle: const TextStyle(
                                        height: 0,
                                        fontSize: 0,
                                        color: Colors.transparent,
                                      ),
                                      // Remove all error borders from the TextField itself
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        setState(() {
                                          _passwordHasError = true;
                                        });
                                        return '';
                                      }
                                      setState(() {
                                        _passwordHasError = false;
                                      });
                                      return null;
                                    },
                                    onChanged: (value) {
                                      if (_passwordHasError) {
                                        setState(() {
                                          _passwordHasError = false;
                                        });
                                      }
                                    },
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Error message if login fails
                                if (_errorMessage != null)
                                  ErrorMessage(
                                    message: _errorMessage!,
                                    onDismiss: () {
                                      setState(() {
                                        _errorMessage = null;
                                      });
                                    },
                                  ),
                                
                                // Sign In button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _login();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.meaRed,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'SIGN IN',
                                      style: GoogleFonts.poppins(
                                        fontSize: 20,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Forgot Password
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: GestureDetector(
                                    onTap: () {
                                      // Handle forgot password
                                    },
                                    child: Text(
                                      'Forgot Password?',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white,
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.white,
                                      ),
                                    ),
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

                // Don't have an account - positioned at bottom
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 15.0,
                    // left: 24.0,
                    // right: 24.0,
                  ),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign Up',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.meaRed,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  // Navigate to sign up screen
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => const SignUpTypeScreen(),
                                    ),
                                  );
                                },
                        ),
                      ],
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
}
