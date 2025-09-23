import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/utils/app_icons.dart';
import 'package:mea_mobile/screens/force_profile_update_panel.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/auth/password_reset_service.dart';
import 'package:mea_mobile/services/api/api_exception.dart';
import 'package:mea_mobile/services/biometric_service.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'package:mea_mobile/widgets/error_message.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

// Enum to track the current step in the password reset flow
enum PasswordResetStep {
  none, // Not in reset flow
  requestOtp, // Step 1: Request OTP
  verifyOtp, // Step 2: Verify OTP
  resetPassword, // Step 3: Reset password
}

class _SignInScreenState extends State<SignInScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _passwordResetService = PasswordResetService();
  final _biometricService = BiometricService();

  // Password reset controllers
  final _resetEmailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Password reset state
  PasswordResetStep _resetStep = PasswordResetStep.none;
  String? _resetToken;
  String? _resetErrorMessage;
  bool _isResetting = false;

  // Focus nodes to detect keyboard visibility
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  // Focus nodes for reset flow
  final _resetEmailFocusNode = FocusNode();
  final _otpFocusNode = FocusNode();
  final _newPasswordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  // Animation controller for smooth transitions
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  bool _obscurePassword = true;
  bool _emailHasError = false;
  bool _passwordHasError = false;
  String? _errorMessage;
  bool _isKeyboardVisible = false;

  // Biometric and credential saving state
  bool _saveCredentials = false;
  bool _useBiometrics = false;
  bool _biometricSupported = false;
  bool _credentialsLoaded = false;
  String? _biometricType;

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

      // Save credentials if the user opted to save them
      if (user != null) {
        await _saveCredentialsAfterLogin(user.id.toString());
      }

      bool needsProfileUpdate = false;
      if (user != null) {
        // Check for missing/invalid fields
        if (user.userTypeString == 'regular') {
          needsProfileUpdate = false;
        } else if (user.email.isEmpty ||
            user.userTypeString.isEmpty ||
            user.gender == null ||
            user.gender!.isEmpty ||
            user.address == null ||
            user.address!.isEmpty ||
            user.email.endsWith('@example.com')) {
          needsProfileUpdate = true;
        }
      }

      if (needsProfileUpdate) {
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder:
                (context) => ForceProfileUpdatePanel(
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

    // Initialize biometric authentication
    _initializeBiometrics();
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

    // Dispose login focus nodes and listeners
    _emailFocusNode.removeListener(_onFocusChange);
    _passwordFocusNode.removeListener(_onFocusChange);
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();

    // Dispose reset flow focus nodes
    _resetEmailFocusNode.dispose();
    _otpFocusNode.dispose();
    _newPasswordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    // Dispose controllers
    _emailController.dispose();
    _passwordController.dispose();
    _resetEmailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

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

  // Start the password reset flow
  void _startPasswordReset() {
    setState(() {
      _resetStep = PasswordResetStep.requestOtp;
      _resetErrorMessage = null;
      // Pre-fill the email if it's already entered in the login form
      if (_emailController.text.isNotEmpty) {
        _resetEmailController.text = _emailController.text;
      }
    });
  }

  // Cancel the password reset flow and return to login
  void _cancelPasswordReset() {
    setState(() {
      _resetStep = PasswordResetStep.none;
      _resetErrorMessage = null;
      _resetToken = null;
      _isResetting = false;

      // Clear reset form fields
      _resetEmailController.clear();
      _otpController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    });
  }

  // Request OTP for password reset
  Future<void> _requestResetOtp() async {
    if (_resetEmailController.text.isEmpty) {
      setState(() {
        _resetErrorMessage = 'Please enter your email address';
      });
      return;
    }

    setState(() {
      _isResetting = true;
      _resetErrorMessage = null;
    });

    try {
      // Show loading dialog
      LoadingDialog.show(context);

      // Call API to request OTP
      await _passwordResetService.requestResetOtp(
        _resetEmailController.text.trim(),
      );

      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      // Move to next step
      setState(() {
        _resetStep = PasswordResetStep.verifyOtp;
        _isResetting = false;
      });
    } on ApiException catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = e.message;
        _isResetting = false;
      });
    } catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = 'An unexpected error occurred. Please try again.';
        _isResetting = false;
      });
    }
  }

  // Verify OTP
  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty) {
      setState(() {
        _resetErrorMessage = 'Please enter the OTP sent to your email';
      });
      return;
    }

    setState(() {
      _isResetting = true;
      _resetErrorMessage = null;
    });

    try {
      // Show loading dialog
      LoadingDialog.show(context);

      // Call API to verify OTP
      final token = await _passwordResetService.verifyResetOtp(
        _resetEmailController.text.trim(),
        _otpController.text.trim(),
      );

      // Hide loading dialog
      if (!mounted) return;
      LoadingDialog.hide(context);

      // Explicitly dismiss keyboard to reset keyboard type
      FocusScope.of(context).unfocus();

      // Add a small delay to ensure keyboard is fully dismissed
      await Future.delayed(const Duration(milliseconds: 100));

      // Move to next step
      if (mounted) {
        setState(() {
          _resetToken = token;
          _resetStep = PasswordResetStep.resetPassword;
          _isResetting = false;
        });
      }
    } on ApiException catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = e.message;
        _isResetting = false;
      });
    } catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = 'An unexpected error occurred. Please try again.';
        _isResetting = false;
      });
    }
  }

  // Reset password
  Future<void> _resetPassword() async {
    // Validate password fields
    if (_newPasswordController.text.isEmpty) {
      setState(() {
        _resetErrorMessage = 'Please enter a new password';
      });
      return;
    }

    if (_newPasswordController.text.length < 6) {
      setState(() {
        _resetErrorMessage = 'Password must be at least 6 characters long';
      });
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _resetErrorMessage = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _isResetting = true;
      _resetErrorMessage = null;
    });

    try {
      // Show loading dialog
      LoadingDialog.show(context);

      // Call API to reset password
      final message = await _passwordResetService.resetPassword(
        _resetToken!,
        _newPasswordController.text,
        _confirmPasswordController.text,
      );

      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      // Show success message and return to login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Reset to login screen
      _cancelPasswordReset();

      // Pre-fill the email for login
      _emailController.text = _resetEmailController.text;
    } on ApiException catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = e.message;
        _isResetting = false;
      });
    } catch (e) {
      // Hide loading dialog
      if (mounted) LoadingDialog.hide(context);

      setState(() {
        _resetErrorMessage = 'An unexpected error occurred. Please try again.';
        _isResetting = false;
      });
    }
  }

  // Initialize biometric authentication features
  Future<void> _initializeBiometrics() async {
    try {
      // Check biometric support
      final isSupported = await _biometricService.hasBiometricSupport;
      final biometricType = await _biometricService.getBiometricDescription();

      if (mounted) {
        setState(() {
          _biometricSupported = isSupported;
          _biometricType = biometricType;
        });
      }

      // Load saved credentials if available
      await _loadSavedCredentials();

      // Check if biometric authentication is enabled
      if (isSupported) {
        final biometricEnabled = await _biometricService.isBiometricEnabled;
        if (mounted) {
          setState(() {
            _useBiometrics = biometricEnabled;
          });
        }

        // Try biometric authentication if credentials are saved and biometric is enabled
        // if (biometricEnabled && _credentialsLoaded) {
        //   await _authenticateWithBiometrics();
        // }
      }
    } catch (e) {
      debugPrint('Error initializing biometrics: $e');
    }
  }

  // Load saved credentials from secure storage
  Future<void> _loadSavedCredentials() async {
    try {
      final credentials = await _biometricService.getSavedCredentials();
      if (credentials != null && mounted) {
        setState(() {
          _emailController.text = credentials.username;
          _passwordController.text = credentials.password;
          _saveCredentials = true;
          _credentialsLoaded = credentials.username.isNotEmpty;
        });
      } else {
        // No saved credentials found, ensure checkboxes are unchecked
        if (mounted) {
          setState(() {
            _saveCredentials = false;
            _useBiometrics = false;
            _credentialsLoaded = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading saved credentials: $e');
    }
  }

  // Authenticate using biometrics
  Future<void> _authenticateWithBiometrics() async {
    try {
      final result = await _biometricService.authenticateWithBiometrics();

      if (result == BiometricAuthResult.success) {
        // Biometric authentication successful, proceed with login
        await _login();
      } else if (result == BiometricAuthResult.failed) {
        // Show error but don't block manual login
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Biometric authentication failed. Please use your password.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Biometric authentication unavailable. Please use your password.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // Save credentials after successful login
  Future<void> _saveCredentialsAfterLogin(String userId) async {
    if (_saveCredentials) {
      try {
        await _biometricService.saveCredentials(
          username: _emailController.text.trim(),
          password: _passwordController.text,
          userId: userId,
        );

        // Enable biometric authentication if user opted for it
        if (_useBiometrics && _biometricSupported) {
          await _biometricService.setBiometricEnabled(_useBiometrics);
        }
      } catch (e) {
        debugPrint('Error saving credentials: $e');
      }
    }
  }

  // Build the password reset form based on the current step
  Widget _buildPasswordResetForm() {
    // Common form styling
    final inputDecoration =
        (String hintText, IconData icon) => InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 16,
          ),
        );

    // Common button styling
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: AppTheme.meaRed,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    // Common text button styling
    final textButtonStyle = TextButton.styleFrom(
      foregroundColor: Colors.white,
      textStyle: GoogleFonts.poppins(
        fontSize: 14,
        decoration: TextDecoration.underline,
      ),
    );

    // Title based on current step
    String title;
    switch (_resetStep) {
      case PasswordResetStep.requestOtp:
        title = 'Forgot Password';
        break;
      case PasswordResetStep.verifyOtp:
        title = 'Verify OTP';
        break;
      case PasswordResetStep.resetPassword:
        title = 'Reset Password';
        break;
      default:
        title = '';
    }

    // Subtitle based on current step
    String subtitle;
    switch (_resetStep) {
      case PasswordResetStep.requestOtp:
        subtitle = 'Enter your email to receive a verification code';
        break;
      case PasswordResetStep.verifyOtp:
        subtitle = 'Enter the code sent to ${_resetEmailController.text}';
        break;
      case PasswordResetStep.resetPassword:
        subtitle = 'Create a new password for your account';
        break;
      default:
        subtitle = '';
    }

    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          // Subtitle
          Text(
            subtitle,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 30),

          // Error message if reset fails
          if (_resetErrorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(179),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _resetErrorMessage!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _resetErrorMessage = null;
                      });
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),

          // Form fields based on current step
          if (_resetStep == PasswordResetStep.requestOtp)
            Container(
              decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
              child: TextFormField(
                controller: _resetEmailController,
                focusNode: _resetEmailFocusNode,
                keyboardType: TextInputType.emailAddress,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: inputDecoration('Email', Icons.email),
              ),
            ),

          if (_resetStep == PasswordResetStep.verifyOtp)
            Container(
              decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
              child: TextFormField(
                controller: _otpController,
                focusNode: _otpFocusNode,
                keyboardType: TextInputType.number, // Number keyboard for OTP
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: inputDecoration('Verification Code', Icons.lock),
              ),
            ),

          if (_resetStep == PasswordResetStep.resetPassword) ...[
            Container(
              decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
              child: TextFormField(
                controller: _newPasswordController,
                focusNode: _newPasswordFocusNode,
                obscureText: true,
                keyboardType:
                    TextInputType
                        .visiblePassword, // Show full keyboard for passwords
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: inputDecoration('New Password', Icons.lock),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
              child: TextFormField(
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocusNode,
                obscureText: true,
                keyboardType:
                    TextInputType
                        .visiblePassword, // Show full keyboard for passwords
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                decoration: inputDecoration('Confirm Password', Icons.lock),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Action button based on current step
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed:
                  _isResetting
                      ? null
                      : () {
                        _dismissKeyboard();

                        switch (_resetStep) {
                          case PasswordResetStep.requestOtp:
                            _requestResetOtp();
                            break;
                          case PasswordResetStep.verifyOtp:
                            _verifyOtp();
                            break;
                          case PasswordResetStep.resetPassword:
                            _resetPassword();
                            break;
                          default:
                            break;
                        }
                      },
              style: buttonStyle,
              child: Text(
                _isResetting
                    ? 'PROCESSING...'
                    : _resetStep == PasswordResetStep.requestOtp
                    ? 'SEND CODE'
                    : _resetStep == PasswordResetStep.verifyOtp
                    ? 'VERIFY CODE'
                    : 'RESET PASSWORD',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Back to sign in button
          TextButton(
            onPressed: () {
              _dismissKeyboard();
              _cancelPasswordReset();
            },
            style: textButtonStyle,
            child: Text('Back to Sign In'),
          ),
        ],
      ),
    );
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
                          child:
                              _resetStep == PasswordResetStep.none
                                  ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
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
                                            height: 170,
                                            child: Center(
                                              child: Image.asset(
                                                AppAssets.logo,
                                                width: 170,
                                                height: 170,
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
                                              style:
                                                  GoogleFonts.playfairDisplay(
                                                    fontSize:
                                                        30 -
                                                        (6 *
                                                            _slideAnimation
                                                                .value),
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
                                                        (2 *
                                                            _slideAnimation
                                                                .value),
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                Container(
                                                  width: 100,
                                                  height: 1,
                                                  color: Colors.white,
                                                  margin: const EdgeInsets.only(
                                                    top: 4,
                                                  ),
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
                                            height:
                                                40 -
                                                (20 * _slideAnimation.value),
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
                                                color: Colors.black.withAlpha(
                                                  128,
                                                ),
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
                                                  hintStyle:
                                                      GoogleFonts.poppins(
                                                        fontSize: 14,
                                                        color: Colors.white70,
                                                      ),
                                                  prefixIcon: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10.0,
                                                        ),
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
                                                  focusedErrorBorder:
                                                      InputBorder.none,
                                                ),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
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
                                                color: Colors.black.withAlpha(
                                                  128,
                                                ),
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
                                                  hintStyle:
                                                      GoogleFonts.poppins(
                                                        fontSize: 14,
                                                        color: Colors.white70,
                                                      ),
                                                  prefixIcon: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10.0,
                                                        ),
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
                                                  focusedErrorBorder:
                                                      InputBorder.none,
                                                ),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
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
                                                  backgroundColor:
                                                      AppTheme.meaRed,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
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

                                            // Biometric login button (only if biometric is enabled and credentials are saved)
                                            if (_biometricSupported &&
                                                _credentialsLoaded &&
                                                _useBiometrics)
                                              Column(
                                                children: [
                                                  const SizedBox(height: 12),

                                                  // OR separator
                                                  Row(
                                                    children: [
                                                      const Expanded(
                                                        child: Divider(
                                                          color: Colors.white54,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 16,
                                                            ),
                                                        child: Text(
                                                          'OR',
                                                          style:
                                                              GoogleFonts.poppins(
                                                                fontSize: 12,
                                                                color:
                                                                    Colors
                                                                        .white54,
                                                              ),
                                                        ),
                                                      ),
                                                      const Expanded(
                                                        child: Divider(
                                                          color: Colors.white54,
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  const SizedBox(height: 12),

                                                  // Biometric login button
                                                  SizedBox(
                                                    width: double.infinity,
                                                    height: 50,
                                                    child: OutlinedButton.icon(
                                                      onPressed:
                                                          _authenticateWithBiometrics,
                                                      icon: const Icon(
                                                        Icons.fingerprint,
                                                        color: Colors.white,
                                                      ),
                                                      label: Text(
                                                        'Sign in with $_biometricType',
                                                        style:
                                                            GoogleFonts.poppins(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                      ),
                                                      style: OutlinedButton.styleFrom(
                                                        side: const BorderSide(
                                                          color: Colors.white70,
                                                          width: 1.5,
                                                        ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                            const SizedBox(height: 16),

                                            // Biometric and credential saving options
                                            const SizedBox(height: 8),

                                            // Remember credentials checkbox
                                            Row(
                                              children: [
                                                Transform.scale(
                                                  scale: 0.9,
                                                  child: Checkbox(
                                                    value: _saveCredentials,
                                                    onChanged: (value) async {
                                                      setState(() {
                                                        _saveCredentials =
                                                            value ?? false;
                                                        // If user unchecks save credentials, also uncheck biometrics
                                                        if (!_saveCredentials) {
                                                          _useBiometrics =
                                                              false;
                                                        }
                                                      });

                                                      // Immediately clear saved credentials when unchecked
                                                      if (!_saveCredentials) {
                                                        try {
                                                          await _biometricService
                                                              .clearSavedCredentials();
                                                          await _biometricService
                                                              .setBiometricEnabled(
                                                                false,
                                                              );

                                                          // Clear form fields to show immediate feedback
                                                          _emailController
                                                              .clear();
                                                          _passwordController
                                                              .clear();

                                                          setState(() {
                                                            _credentialsLoaded =
                                                                false;
                                                          });

                                                          debugPrint(
                                                            'Cleared saved credentials and disabled biometric',
                                                          );
                                                        } catch (e) {
                                                          debugPrint(
                                                            'Error clearing credentials: $e',
                                                          );
                                                        }
                                                      }
                                                    },
                                                    activeColor:
                                                        AppTheme.meaRed,
                                                    checkColor: Colors.white,
                                                    side: const BorderSide(
                                                      color: Colors.white70,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    'Remember my credentials',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Biometric authentication checkbox (only if supported)
                                            if (_biometricSupported &&
                                                _saveCredentials)
                                              Row(
                                                children: [
                                                  Transform.scale(
                                                    scale: 0.9,
                                                    child: Checkbox(
                                                      value: _useBiometrics,
                                                      onChanged: (value) async {
                                                        setState(() {
                                                          _useBiometrics =
                                                              value ?? false;
                                                        });

                                                        // Immediately disable biometric when unchecked
                                                        if (!_useBiometrics) {
                                                          try {
                                                            await _biometricService
                                                                .setBiometricEnabled(
                                                                  false,
                                                                );
                                                            debugPrint(
                                                              'Disabled biometric authentication',
                                                            );
                                                          } catch (e) {
                                                            debugPrint(
                                                              'Error disabling biometric: $e',
                                                            );
                                                          }
                                                        }
                                                      },
                                                      activeColor:
                                                          AppTheme.meaRed,
                                                      checkColor: Colors.white,
                                                      side: const BorderSide(
                                                        color: Colors.white70,
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      'Use $_biometricType for future logins',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontSize: 12,
                                                            color: Colors.white,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                            const SizedBox(height: 8),

                                            // Forgot Password
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: GestureDetector(
                                                onTap: () {
                                                  // Dismiss keyboard when tapped
                                                  _dismissKeyboard();

                                                  // Start password reset flow
                                                  _startPasswordReset();
                                                },
                                                child: Text(
                                                  'Forgot Password?',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                    decoration:
                                                        TextDecoration
                                                            .underline,
                                                    decorationColor:
                                                        Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                  : _buildPasswordResetForm(),
                        ),
                      );
                    },
                  ),
                ),

                // Don't have an account - positioned at bottom
                // Padding(
                //   padding: const EdgeInsets.only(
                //     bottom: 15.0,
                //     // left: 24.0,
                //     // right: 24.0,
                //   ),
                //   child: RichText(
                //     text: TextSpan(
                //       text: "Don't have an account? ",
                //       style: GoogleFonts.poppins(
                //         fontSize: 14,
                //         color: Colors.white,
                //       ),
                //       children: [
                //         TextSpan(
                //           text: 'Sign Up',
                //           style: GoogleFonts.poppins(
                //             fontSize: 14,
                //             fontWeight: FontWeight.bold,
                //             color: AppTheme.meaRed,
                //             decoration: TextDecoration.underline,
                //           ),
                //           recognizer:
                //               TapGestureRecognizer()
                //                 ..onTap = () {
                //                   // Dismiss keyboard when sign up is tapped
                //                   _dismissKeyboard();

                //                   // Navigate to sign up screen
                //                   Navigator.push(
                //                     context,
                //                     MaterialPageRoute(
                //                       builder:
                //                           (context) =>
                //                               const OthersSignUpScreen(),
                //                       // builder:
                //                       //     (context) => const SignUpTypeScreen(),
                //                     ),
                //                   );
                //                 },
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
