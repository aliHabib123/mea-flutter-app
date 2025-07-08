import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/screens/signup/cabin_crew_signup_screen.dart';
// import 'package:mea_mobile/screens/signup/pilot_signup_screen.dart';
// Commented out organization imports
// import 'package:mea_mobile/screens/signup/organization1_signup_screen.dart';
// import 'package:mea_mobile/screens/signup/organization2_signup_screen.dart';
// import 'package:mea_mobile/screens/signup/organization3_signup_screen.dart';
import 'package:mea_mobile/screens/signup/others_signup_screen.dart';

class SignUpTypeScreen extends StatelessWidget {
  const SignUpTypeScreen({super.key});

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
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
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

                      // General Sign Up button (Others)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => const OthersSignUpScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.meaRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: Text(
                            'SIGN UP',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 50),

                      // Or separator
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: Colors.white.withAlpha(128),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Text(
                              'OR',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: Colors.white.withAlpha(128),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 50),

                      // Guidance text for crew members
                      Text(
                        'If you are a Cabin Crew member or Pilot, please select below:',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Crew type options
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        children: [
                          // Cabin Crew option
                          _buildUserTypeCard(
                            context,
                            'CABIN CREW',
                            AppAssets.cabinCrewIcon,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const CabinCrewSignUpScreen(),
                                ),
                              );
                            },
                          ),

                          // Pilot option
                          _buildUserTypeCard(
                            context,
                            'PILOT',
                            AppAssets.pilotIcon,
                            () {
                              // Show coming soon message
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pilot signup coming soon!'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),

                          // Organization 1 option - commented out
                          /*
                        _buildUserTypeCard(
                          context,
                          'ORGANIZATION 1',
                          AppAssets.cabinCrewIcon,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Organization1SignUpScreen(),
                              ),
                            );
                          },
                        ),
                        */

                          // Organization 2 option - commented out
                          /*
                        _buildUserTypeCard(
                          context,
                          'ORGANIZATION 2',
                          AppAssets.pilotIcon,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Organization2SignUpScreen(),
                              ),
                            );
                          },
                        ),
                        */

                          // Organization 3 option - commented out
                          /*
                        _buildUserTypeCard(
                          context,
                          'ORGANIZATION 3',
                          AppAssets.cabinCrewIcon,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Organization3SignUpScreen(),
                              ),
                            );
                          },
                        ),
                        */
                        ],
                      ),
                      const SizedBox(height: 100),

                      // Have an account? Sign in text
                      RichText(
                        text: TextSpan(
                          text: "Have an account? ",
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserTypeCard(
    BuildContext context,
    String title,
    String iconPath,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.transparent),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon in a circle
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Image.asset(iconPath, color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            // Title
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
