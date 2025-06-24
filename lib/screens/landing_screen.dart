import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/signin_screen.dart';
import 'package:mea_mobile/screens/signup/others_signup_screen.dart';
// import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/screens/syndicate_registration_screen.dart';
import 'package:mea_mobile/screens/vendor/vendor_login_screen.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No appBar to ensure full-screen experience
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.landingBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(color: Colors.black.withAlpha(102)),
          child: SafeArea(
            // SafeArea ensures content isn't hidden behind status bar or notches
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),

                  // MEA Logo
                  Image.asset(AppAssets.logo, width: 170, height: 170),
                  const SizedBox(height: 0),

                  // Welcome text
                  Text(
                    'Welcome!',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 0),

                  // Subtitle
                  Text(
                    'Discover amazing offers, services and products tailored for you.',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Buttons Row (Create Account and Sign In)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Create Account Button
                      // ElevatedButton(
                      //   onPressed: () {
                      //     // Navigate to account creation
                      //     Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         // builder: (context) => const SignUpTypeScreen(),
                      //         builder: (context) => const OthersSignUpScreen(),
                      //       ),
                      //     );
                      //   },
                      //   style: ElevatedButton.styleFrom(
                      //     backgroundColor: AppTheme.meaBlue,
                      //     foregroundColor: Colors.white,
                      //     minimumSize: const Size(0, 50),
                      //     padding: const EdgeInsets.symmetric(
                      //       horizontal: 20,
                      //       vertical: 15,
                      //     ),
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //   ),
                      //   child: Text(
                      //     'CREATE ACCOUNT',
                      //     style: GoogleFonts.poppins(
                      //       fontSize: 16,
                      //       color: Colors.white,
                      //     ),
                      //   ),
                      // ),

                      // const SizedBox(width: 16),

                      // Sign In Button
                      ElevatedButton(
                        onPressed: () {
                          // Navigate to sign in screen
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SignInScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRedOpacity75,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'SIGN IN',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Register to Syndicate Button
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to syndicate registration
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => const SyndicateRegistrationScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'REGISTER TO THE SYNDICATE',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Login as Business Button
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to vendor login screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VendorLoginScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaBlue.withOpacity(0.8),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'LOGIN AS BUSINESS',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
