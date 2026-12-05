import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/widget/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ModeService.loadMode();

  runApp(Asterine());
}

class Asterine extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppMode>(
      valueListenable: ModeService.currentMode,
      builder: (context, value, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Asterine',
          theme:  value == AppMode.customer
              ? AppTheme.customer
              : AppTheme.business,
          home: AuthGate(),
        );
      }
    );
  }
}

@Preview(name: 'Preview Page', size: Size(300, 650))
Widget mySampleText() {
  return Asterine();
}
