import 'package:flutter/material.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/pages/business/main.dart';
import 'package:frontend/pages/customer/main.dart';
import 'package:frontend/pages/welcome.dart';
import 'package:frontend/services/api.dart';
import 'package:frontend/services/auth.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthGate extends StatefulWidget {
  const new({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<List<dynamic>> _sessionFuture;

  @override
  void initState() {
    super.initState();

    _sessionFuture = Future.wait<dynamic>([
      ApiService.getToken(),
      ModeService.loadMode(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Error accessing user session')),
          );
        }

        final token = snapshot.data![0] as String?;
        final mode = snapshot.data![1] as AppMode;

        if (token == null || token.isEmpty) {
          return const WelcomePage();
        }

        if (JwtDecoder.isExpired(token)) {
          AuthService.logout();
          return const WelcomePage();
        }

        switch (mode) {
          case AppMode.customer:
            return const CustomerMainPage();

          case AppMode.business:
            return const BusinessMainPage();
        }
      },
    );
  }
}
