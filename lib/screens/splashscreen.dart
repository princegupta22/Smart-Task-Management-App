import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smart_task_management/const/appassets.dart';
import 'package:smart_task_management/const/colors.dart';
import 'package:smart_task_management/screens/auth/login_screen.dart';
import 'package:smart_task_management/screens/dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // short delay for splash, then decide where to route based on session
    Timer(const Duration(milliseconds: 800), () async {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user != null) {
        // try to fetch profile name
        try {
          final resp = await client
              .from('profiles')
              .select('name')
              .eq('user_id', user.id)
              .maybeSingle();
          final name = resp != null && resp['name'] != null
              ? resp['name'] as String
              : '';
          Get.off(() => DashboardScreen(userName: name));
          return;
        } catch (_) {
          Get.off(() => const DashboardScreen());
          return;
        }
      }

      Get.off(() => const LoginScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: Image.asset(AppAssets.onboarding, fit: BoxFit.cover)),
    );
  }
}
