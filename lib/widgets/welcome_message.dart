import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class WelcomeMessage extends StatelessWidget {
  const WelcomeMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Hello World!',
          style: Theme.of(context).textTheme.amalfiCoast(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Welcome to MEA Flutter App',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
