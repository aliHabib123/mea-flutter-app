import 'package:flutter/material.dart';
import 'package:mea_mobile/config/app_config.dart';
import 'package:mea_mobile/screens/landing_screen.dart';
import 'package:mea_mobile/screens/home_screen.dart';
import 'package:mea_mobile/screens/signin_screen.dart';
import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/screens/signup/cabin_crew_signup_screen.dart';
import 'package:mea_mobile/screens/drawer_screens/drawer_screens.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingScreen(),
        '/signin': (context) => const SignInScreen(),
        '/signup': (context) => const SignUpTypeScreen(),
        '/signup/cabin-crew': (context) => const CabinCrewSignUpScreen(),
        '/home': (context) => const HomeScreen(),
        
        // Drawer screen routes
        '/personal-schedule': (context) => const PersonalScheduleScreen(),
        '/mutual': (context) => const MutualScreen(),
        '/request-form': (context) => const RequestFormScreen(),
        '/voting': (context) => const VotingScreen(),
        '/transport-complaint': (context) => const TransportComplaintScreen(),
        '/complaint': (context) => const ComplaintScreen(),
        '/insurance': (context) => const InsuranceScreen(),
        '/events-reservation': (context) => const EventsReservationScreen(),
        '/media': (context) => const MediaScreen(),
        '/annual-leaves': (context) => const AnnualLeavesScreen(),
        '/about-us': (context) => const AboutUsScreen(),
        '/contact-us': (context) => const ContactUsScreen(),
      },
    );
  }
}
