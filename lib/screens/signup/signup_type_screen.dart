import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/screens/signup/cabin_crew_signup_screen.dart';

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
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(100),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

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

                  const SizedBox(height: 40),

                  // User type options
                  Expanded(
                    child: GridView.count(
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
                                builder: (context) => const CabinCrewSignUpScreen(),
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
                            // Will be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coming soon'),
                              ),
                            );
                          },
                        ),

                        // Organization 1 option
                        _buildUserTypeCard(
                          context,
                          'ORGANIZATION 1',
                          AppAssets.cabinCrewIcon,
                          () {
                            // Will be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coming soon'),
                              ),
                            );
                          },
                        ),

                        // Organization 3 option
                        _buildUserTypeCard(
                          context,
                          'ORGANIZATION 3',
                          AppAssets.pilotIcon,
                          () {
                            // Will be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coming soon'),
                              ),
                            );
                          },
                        ),

                        // Orga 3 option
                        _buildUserTypeCard(
                          context,
                          'ORGA 3',
                          AppAssets.cabinCrewIcon,
                          () {
                            // Will be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coming soon'),
                              ),
                            );
                          },
                        ),

                        // Others option
                        _buildUserTypeCard(
                          context,
                          'OTHERS',
                          AppAssets.pilotIcon,
                          () {
                            // Will be implemented later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coming soon'),
                              ),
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
        decoration: BoxDecoration(
          color: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon in a circle
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Image.asset(
                  iconPath,
                  color: Colors.white,
                ),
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
