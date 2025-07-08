import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mea_mobile/config/app_config.dart';
import 'package:mea_mobile/screens/auth_check_screen.dart';
import 'package:mea_mobile/screens/landing_screen.dart';
import 'package:mea_mobile/screens/signin_screen.dart';
import 'package:mea_mobile/screens/signup/signup_type_screen.dart';
import 'package:mea_mobile/screens/signup/cabin_crew_signup_screen.dart';
import 'package:mea_mobile/screens/shell_screen.dart';
import 'package:mea_mobile/screens/edit_profile_screen.dart';
import 'package:mea_mobile/services/app_lifecycle_manager.dart';

import 'package:mea_mobile/screens/vendor/vendor_auth_check_screen.dart';
import 'package:mea_mobile/screens/vendor/vendor_home_screen.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/screens/drawer_screens/personal_schedule_screen.dart';

class App extends StatelessWidget {
  final GlobalKey<NavigatorState>? navigatorKey;
  final File? initialSharedPdf;
  
  const App({super.key, this.navigatorKey, this.initialSharedPdf});

  @override
  Widget build(BuildContext context) {
    return AppLifecycleManager(
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
        child: MaterialApp(
          navigatorKey: navigatorKey,
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          // If there's a shared PDF, use home instead of initialRoute to avoid navigation issues
          home: initialSharedPdf != null
              ? PersonalScheduleScreen(sharedPdf: initialSharedPdf)
              : null,
          // Only use initialRoute if no shared PDF is provided
          initialRoute: initialSharedPdf == null ? '/auth-check' : null,
          routes: {
        // Add vendor routes
        '/vendor-auth-check': (context) => const VendorAuthCheckScreen(),
        '/vendor-home': (context) => const VendorHomeScreen(),
        '/auth-check': (context) => const AuthCheckScreen(),
        '/': (context) => const LandingScreen(),
        '/signin': (context) => const SignInScreen(),
        '/signup': (context) => const SignUpTypeScreen(),
        '/signup/cabin-crew': (context) => const CabinCrewSignUpScreen(),
        // Main app shell with persistent navigation
        '/home': (context) => const ShellScreen(initialRoute: '/home'),
        
        // All these routes now use the ShellScreen with different initial routes
        '/personal-schedule': (context) => const ShellScreen(initialRoute: '/personal-schedule'),
        '/mutual': (context) => const ShellScreen(initialRoute: '/mutual'),
        '/request-form': (context) => const ShellScreen(initialRoute: '/request-form'),
        '/voting': (context) => const ShellScreen(initialRoute: '/voting'),
        '/transport-complaint': (context) => const ShellScreen(initialRoute: '/transport-complaint'),
        '/complaint': (context) => const ShellScreen(initialRoute: '/complaint'),
        '/insurance': (context) => const ShellScreen(initialRoute: '/insurance'),
        '/events-reservation': (context) => const ShellScreen(initialRoute: '/events-reservation'),
        '/media': (context) => const ShellScreen(initialRoute: '/media'),
        '/annual-leaves': (context) => const ShellScreen(initialRoute: '/annual-leaves'),
        '/about-us': (context) => const ShellScreen(initialRoute: '/about-us'),
        '/contact-us': (context) => const ShellScreen(initialRoute: '/contact-us'),
        '/my-sales-box': (context) => const ShellScreen(initialRoute: '/my-sales-box'),
        '/edit-profile': (context) => const EditProfileScreen(),
      },
        ),
      ),
    );
  }
}
