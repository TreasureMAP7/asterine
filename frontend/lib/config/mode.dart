import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppMode { customer, business }

class ModeService {
  static const String _modeKey = 'app_mode';

  static final ValueNotifier<AppMode> currentMode = ValueNotifier(
    AppMode.customer,
  );

  static Future<void> saveMode(AppMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode.name);

    currentMode.value = mode;
  }

  static Future<AppMode> loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString(_modeKey);

    final selectedMode = mode != null
        ? AppMode.values.byName(mode)
        : AppMode.customer;

    currentMode.value = selectedMode;

    return selectedMode;
  }

  static String get logoAsset {
    return currentMode.value == AppMode.customer
        ? 'assets/images/asterine_customer.png'
        : 'assets/images/asterine_business.png';
  }
}
