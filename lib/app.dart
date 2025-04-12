import 'package:flutter/material.dart';
import 'package:mea_mobile/config/app_config.dart';
import 'package:mea_mobile/screens/landing_screen.dart';
import 'package:mea_mobile/screens/home_screen.dart';
import 'package:mea_mobile/screens/signin_screen.dart';
import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/screens/signup/cabin_crew_signup_screen.dart';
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
      },
    );
  }
}
