import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';

void main() {
  runApp(Asterine());
}

class Asterine extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Asterine',
      theme: AppTheme.customer,
      // home: const WelcomePage(),
    );
  }
}
