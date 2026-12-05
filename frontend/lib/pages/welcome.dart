import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/login.dart';

class WelcomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            spacing: 12,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/asterine_default.png",
                width: 300,
                height: 250,
                fit: BoxFit.cover,
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.customerMain,
                  minimumSize: Size(MediaQuery.sizeOf(context).width, 50),
                ),
                onPressed: () async {
                  await ModeService.saveMode(AppMode.customer);

                  if (!context.mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: Text(
                  "Be a Customer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight(500),
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.businessMain,
                  minimumSize: Size(MediaQuery.sizeOf(context).width, 50),
                ),
                onPressed: () async {
                  await ModeService.saveMode(AppMode.business);

                  if (!context.mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: Text(
                  "Be a Businessman",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight(500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Preview Page', size: Size(300, 650))
Widget mySampleText() {
  return MaterialApp(theme: AppTheme.customer, home: WelcomePage());
}
