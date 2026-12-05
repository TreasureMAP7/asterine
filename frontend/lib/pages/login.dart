import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart';
import 'package:frontend/pages/register.dart';
import 'package:frontend/services/api.dart';
import 'package:frontend/services/auth.dart';
import 'package:frontend/widget/auth_gate.dart';

import '../config/theme.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _login = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool togglePass = true;
  bool loading = false;

  Future<void> login() async {
    if (!_login.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final response = await AuthService.login({
        'email': emailController.text.trim(),
        'password': passwordController.text,
      });

      if (!mounted) return;

      if (response['success'] == true) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => AuthGate()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            softWrap: true,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> testConnection() async {
    if (!_login.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final response = await ApiService.get("/");

      if (!mounted) return;

      if (response != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => AuthGate()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(12),
          child: Column(
            children: [
              Image.asset(
                ModeService.logoAsset,
                width: 300,
                height: 250,
                fit: BoxFit.cover,
              ),
              Form(
                key: _login,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your email address",
                      style: TextStyle(fontWeight: FontWeight(600)),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(600),
                      ),
                      controller: emailController,
                      decoration: InputDecoration(
                        hint: Text(
                          "user@gmail.com",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight(200),
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            width: 1,
                            color: Color.fromARGB(255, 125, 124, 124),
                          ),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (emailValue) {
                        if (emailValue == null || emailValue.isEmpty) {
                          return "Email is required";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Your password",
                      style: TextStyle(fontWeight: FontWeight(600)),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(600),
                      ),
                      controller: passwordController,
                      decoration: InputDecoration(
                        hint: Text(
                          "min. 8 characters",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight(200),
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            width: 1,
                            color: Color.fromARGB(255, 125, 124, 124),
                          ),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              togglePass = !togglePass;
                              // print(togglePass);
                            });
                          },
                          icon: Icon(
                            togglePass
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      obscureText: togglePass,
                      keyboardType: TextInputType.text,
                      validator: (passValue) {
                        if (passValue == null || passValue.isEmpty) {
                          return "Password is required";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            ModeService.currentMode.value == AppMode.business
                            ? AppColor.businessMain
                            : AppColor.customerMain,
                        minimumSize: Size(MediaQuery.sizeOf(context).width, 50),
                      ),
                      onPressed: loading ? null : login,
                      child: loading
                          ? CircularProgressIndicator()
                          : Text(
                              "Log in",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight(500),
                              ),
                            ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(
                            fontWeight: FontWeight(500),
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => RegisterPage()),
                            );
                          },
                          child: Text(
                            "Sign up",
                            style: TextStyle(
                              fontWeight: FontWeight(500),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
  return MaterialApp(theme: AppTheme.customer, home: LoginPage());
}
