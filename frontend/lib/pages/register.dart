import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:frontend/config/mode.dart' show ModeService, AppMode;
import 'package:frontend/config/theme.dart';
import 'package:frontend/pages/login.dart';
import 'package:frontend/services/auth.dart';
import 'package:frontend/widget/auth_gate.dart';

class RegisterPage extends StatefulWidget {
  const new({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _register = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final userController = TextEditingController();

  bool togglePass = true;
  bool loading = false;

  Future<void> register() async {
    if (!_register.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final response = await AuthService.register({
        'username': userController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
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
          padding: const EdgeInsetsGeometry.all(12),
          child: Column(
            children: [
              Image.asset(
                ModeService.logoAsset,
                width: 300,
                height: 250,
                fit: BoxFit.cover,
              ),
              Form(
                key: _register,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your username",
                      style: TextStyle(fontWeight: FontWeight(600)),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(600),
                      ),
                      controller: userController,
                      decoration: InputDecoration(
                        hint: Text(
                          "john123",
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
                      validator: (userValue) {
                        if (userValue == null || userValue.isEmpty) {
                          return "Username is required";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),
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
                      "Your phone",
                      style: TextStyle(fontWeight: FontWeight(600)),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(600),
                      ),
                      controller: phoneController,
                      decoration: InputDecoration(
                        hint: Text(
                          "08XXXXXXXXX",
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
                      keyboardType: TextInputType.phone,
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
                      onPressed: loading ? null : register,
                      child: loading
                          ? CircularProgressIndicator()
                          : Text(
                              "Sign up",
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
                              MaterialPageRoute(builder: (ctx) => LoginPage()),
                            );
                          },
                          child: Text(
                            "Login",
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
  return MaterialApp(theme: AppTheme.customer, home: RegisterPage());
}
