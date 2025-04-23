import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/services/api/api_constants.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/widgets/loading_dialog.dart';
import 'payment_webview_screen.dart';

class PaymentOptionsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String userType;

  const PaymentOptionsScreen({
    super.key,
    required this.userData,
    required this.userType,
  });

  @override
  State<PaymentOptionsScreen> createState() => _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends State<PaymentOptionsScreen> {
  String? _paymentUrl;
  bool _isLoading = false;
  String _selectedCurrency = 'USD';

  @override
  void initState() {
    super.initState();
  }

  void _onPaymentSuccess() {
    // Process registration after successful payment
    _processRegistration();
  }

  Future<void> _processRegistration() async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const LoadingDialog(message: 'Completing your registration...');
      },
    );

    try {
      // Register user using auth service
      final authService = AuthService();

      if (widget.userType == 'cabin_crew') {
        await authService.registerCabinCrew(
          name: widget.userData['name'],
          email: widget.userData['email'],
          password: widget.userData['password'],
          passwordConfirmation: widget.userData['password'],
          staffNumber: widget.userData['staffNumber'],
          username: widget.userData['email'],
          mobile: widget.userData['mobile'],
          address: widget.userData['address'],
          profilePicture: widget.userData['profilePicture'],
          signature: widget.userData['signature'],
          gender: widget.userData['gender'],
          bloodType: widget.userData['bloodType'],
          title: widget.userData['title'],
        );
      }
      // Add other user types here if needed

      if (!mounted) return;

      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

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
      if (!mounted) return;

      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _initiatePayment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Generate random external ID
      final random = Random();
      final externalId = 100000 + random.nextInt(900000);

      // Set amount based on selected currency
      final amount = _selectedCurrency == 'USD' ? 100.00 : 5000.00;

      // Prepare payment request
      final Map<String, dynamic> paymentData = {
        "amount": amount,
        "currency": _selectedCurrency,
        "invoice": "Payment for MEA Cabin Crew Registration",
        "externalId": externalId,
        "successCallbackUrl":
            "${ApiConstants.baseUrl}/api/whish-pay/success-callback",
        "failureCallbackUrl":
            "${ApiConstants.baseUrl}/api/whish-pay/failure-callback",
        "successRedirectUrl": "${ApiConstants.baseUrl}/payment-success",
        "failureRedirectUrl": "${ApiConstants.baseUrl}/payment-failure",
      };

      debugPrint('Payment request: ${jsonEncode(paymentData)}');

      // Make API call
      final apiService = ApiService();
      final response = await apiService.post(
        '/api/whish-pay/w2w',
        data: paymentData,
      );

      debugPrint('Payment response: ${jsonEncode(response)}');

      if (response['status'] == true && response['data'] != null) {
        final collectUrl = response['data']['collectUrl'];

        setState(() {
          _paymentUrl = collectUrl;
          _isLoading = false;
        });

        // Show payment in WebView
        if (_paymentUrl != null) {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => PaymentWebViewScreen(paymentUrl: _paymentUrl!),
            ),
          );
          if (!mounted) return;
          if (result == 'success') {
            _onPaymentSuccess();
          } else if (result == 'failure') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payment failed. Please try again.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        throw Exception('Failed to initiate payment');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment initiation failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPaymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),

        Text(
          'Select Payment Option',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 10),

        Text(
          'Please select your preferred currency',
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 40),

        // Payment options
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              // USD Option
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedCurrency = 'USD';
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _selectedCurrency == 'USD'
                          ? Colors.white.withAlpha((0.08 * 255).toInt())
                          : Colors.transparent,
                      border: Border.all(
                        color: _selectedCurrency == 'USD'
                            ? AppTheme.meaRed
                            : Colors.white30,
                        width: _selectedCurrency == 'USD' ? 2.5 : 1.0,
                      ),
                      boxShadow: _selectedCurrency == 'USD'
                          ? [
                              BoxShadow(
                                color: AppTheme.meaRed.withAlpha((0.18 * 255).toInt()),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _selectedCurrency == 'USD'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: _selectedCurrency == 'USD'
                                  ? AppTheme.meaRed
                                  : Colors.white54,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'USD',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '24100.00',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Divider(height: 1, color: Colors.white30),
              // LBP Option
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedCurrency = 'LBP';
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _selectedCurrency == 'LBP'
                          ? Colors.white.withAlpha((0.08 * 255).toInt())
                          : Colors.transparent,
                      border: Border.all(
                        color: _selectedCurrency == 'LBP'
                            ? AppTheme.meaRed
                            : Colors.white30,
                        width: _selectedCurrency == 'LBP' ? 2.5 : 1.0,
                      ),
                      boxShadow: _selectedCurrency == 'LBP'
                          ? [
                              BoxShadow(
                                color: AppTheme.meaRed.withAlpha((0.18 * 255).toInt()),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _selectedCurrency == 'LBP'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: _selectedCurrency == 'LBP'
                                  ? AppTheme.meaRed
                                  : Colors.white54,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'LBP',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '5,000.00 LBP',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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

        const SizedBox(height: 40),

        // Pay Now Button
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          height: 55,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _initiatePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              disabledBackgroundColor: AppTheme.meaRed.withAlpha(128),
            ),
            child:
                _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                      'PAY NOW',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
          ),
        ),

        const SizedBox(height: 20),

        // Back Button
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Go Back',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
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
          child: SafeArea(child: _buildPaymentOptions()),
        ),
      ),
    );
  }
}
