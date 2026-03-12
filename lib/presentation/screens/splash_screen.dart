// splash screen
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helper/resources/common_keys.dart';
import '../routes/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Simulate a delay for 3 seconds
    await Future.delayed(const Duration(seconds: 3));

    // Check user id and role in shared preferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString(STR_USER_ID);
    String? role = prefs.getString(STR_ROLE);

    if (userId != null && role != null) {
      // User data found in shared preferences, navigate to the appropriate screen
      switch (role) {
        case 'admin':
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_ADMIN_HOME_SCREEN, (route) => false);
          break;
        case 'voter':
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_VOTER_PROFILE_SETUP_SCREEN, (route) => false);
          break;
        default:
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);
          break;
      }
    } else {

      // Navigator.pushNamedAndRemoveUntil(context, AppRoutes.READ_FINGERPRINT_SCREEN, (route) => false);

      // User data not found in shared preferences, navigate to login screen
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.ON_LOGIN_SCREEN, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset("assets/images/voting_icon.png", height: 300),
      ),
    );
  }
}
