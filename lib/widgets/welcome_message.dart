import 'package:flutter/material.dart';

class WelcomeMessage extends StatelessWidget {
  const WelcomeMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Hello World!',
          style: Theme.of(context).textTheme.displayLarge,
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
