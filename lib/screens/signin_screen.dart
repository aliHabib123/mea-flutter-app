import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/utils/app_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/screens/force_profile_update_panel.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/error_message.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  // Focus nodes to detect keyboard visibility
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  // Animation controller for smooth transitions
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  bool _obscurePassword = true;
  bool _emailHasError = false;
  bool _passwordHasError = false;
  String? _errorMessage;
  bool _isKeyboardVisible = false;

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

      // After login, get the current user and check profile completeness
      final user = await _authService.getCurrentUser();
      bool needsProfileUpdate = false;
      if (user != null) {
        // Check for missing/invalid fields
        if (user.email.isEmpty ||
            user.userTypeString.isEmpty ||
            user.gender == null || user.gender!.isEmpty ||
            user.address == null || user.address!.isEmpty ||
            user.signatureUrl == null || user.signatureUrl!.isEmpty ||
            user.email.endsWith('@example.com')) {
          needsProfileUpdate = true;
        }
      }

      if (needsProfileUpdate) {
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ForceProfileUpdatePanel(
              initialData: {
                'name': user?.name,
                'email': user?.email,
                'mobile': user?.mobile,
                'address': user?.address,
                'staff_number': user?.staffNumber,
                'gender': user?.gender,
                'blood_type': user?.bloodType,
                'user_type': user?.userTypeString,
              },
            ),
          ),
        );
        // After successful update, navigate to home
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } else {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
        }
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
  void initState() {
    super.initState();

    // Register as an observer to detect keyboard visibility
    WidgetsBinding.instance.addObserver(this);

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Create animations
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    // Add listeners to focus nodes
    _emailFocusNode.addListener(_onFocusChange);
    _passwordFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    // Check if either field has focus
    final hasFocus = _emailFocusNode.hasFocus || _passwordFocusNode.hasFocus;

    if (hasFocus != _isKeyboardVisible) {
      setState(() {
        _isKeyboardVisible = hasFocus;
      });

      if (hasFocus) {
        _animationController.forward();
      } else {
        // When focus is lost, ensure keyboard is actually dismissed before reversing animation
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!_emailFocusNode.hasFocus && !_passwordFocusNode.hasFocus) {
            _animationController.reverse();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    // Remove observer
    WidgetsBinding.instance.removeObserver(this);

    _emailFocusNode.removeListener(_onFocusChange);
    _passwordFocusNode.removeListener(_onFocusChange);
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // Handle keyboard visibility changes
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();

    // Need to use Future.microtask to ensure context is available
    Future.microtask(() {
      if (!mounted) return;

      final bottomInset = MediaQuery.of(context).viewInsets.bottom;
      final isKeyboardVisible = bottomInset > 0;

      if (isKeyboardVisible != _isKeyboardVisible) {
        setState(() {
          _isKeyboardVisible = isKeyboardVisible;
        });

        if (isKeyboardVisible) {
          _animationController.forward();
        } else {
          // Add a small delay to ensure keyboard is fully dismissed
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted && MediaQuery.of(context).viewInsets.bottom == 0) {
              _animationController.reverse();

              // Force unfocus to ensure text fields lose focus
              FocusScope.of(context).unfocus();
            }
          });
        }
      }
    });
  }

  // Helper method to dismiss keyboard
  void _dismissKeyboard() {
    FocusScope.of(context).unfocus();

    // Ensure animation reverses when keyboard is dismissed
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && !_isKeyboardVisible) {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use resizeToAvoidBottomInset to let Flutter handle keyboard properly
      resizeToAvoidBottomInset: true,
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
                  child: AnimatedBuilder(
                    animation: _slideAnimation,
                    builder: (context, child) {
                      return SingleChildScrollView(
                        // This makes the content scroll automatically when keyboard appears
                        physics: const ClampingScrollPhysics(),
                        // Apply padding at the top that decreases as the animation progresses
                        padding: EdgeInsets.only(
                          top: 20 * (1 - _slideAnimation.value),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 20),

                              // Logo centered at the top - animated with controller
                              FadeTransition(
                                opacity: Tween<double>(
                                  begin: 1.0,
                                  end: 0.0,
                                ).animate(_fadeAnimation),
                                child: SizeTransition(
                                  sizeFactor: Tween<double>(
                                    begin: 1.0,
                                    end: 0.0,
                                  ).animate(_fadeAnimation),
                                  axisAlignment: 0.0,
                                  child: SizedBox(
                                    height: 200,
                                    child: Center(
                                      child: Image.asset(
                                        AppAssets.logo,
                                        width: 200,
                                        height: 200,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Title - animated with controller
                              AnimatedBuilder(
                                animation: _slideAnimation,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(
                                      0,
                                      -10 * _slideAnimation.value,
                                    ), // Reduced from -20 to -10 to keep title even lower
                                    child: Text(
                                      'Sign In',
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize:
                                            30 - (6 * _slideAnimation.value),
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 5),

                              // Subtitle with underline - animated with controller
                              AnimatedBuilder(
                                animation: _slideAnimation,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(
                                      0,
                                      -10 * _slideAnimation.value,
                                    ), // Reduced from -20 to -10 to keep subtitle even lower
                                    child: Column(
                                      children: [
                                        Text(
                                          'Enter your credentials to continue',
                                          style: GoogleFonts.poppins(
                                            fontSize:
                                                16 -
                                                (2 * _slideAnimation.value),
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
                                  );
                                },
                              ),

                              // Dynamic spacing that changes with animation
                              AnimatedBuilder(
                                animation: _slideAnimation,
                                builder: (context, child) {
                                  return SizedBox(
                                    height: 40 - (20 * _slideAnimation.value),
                                  );
                                },
                              ),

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
                                        focusNode: _emailFocusNode,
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
                                        focusNode: _passwordFocusNode,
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
                                      ErrorMessageWidget(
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
                                          // Dismiss keyboard when button is pressed
                                          _dismissKeyboard();

                                          if (_formKey.currentState!
                                              .validate()) {
                                            _login();
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.meaRed,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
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
                                          // Dismiss keyboard when tapped
                                          _dismissKeyboard();

                                          // Handle forgot password
                                        },
                                        child: Text(
                                          'Forgot Password?',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.white,
                                            decoration:
                                                TextDecoration.underline,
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
                      );
                    },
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
                                  // Dismiss keyboard when sign up is tapped
                                  _dismissKeyboard();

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
