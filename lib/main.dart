import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smart_task_management/screens/splashscreen.dart';

const String supabaseUrl = 'https://cpbkjprmmcyrpvskzwqa.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNwYmtqcHJtbWN5cnB2c2t6d3FhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE2MTAzNDMsImV4cCI6MjA4NzE4NjM0M30.bBy9UOegeqZf0wIKGnfvz0J0zvtpfJdf16_LGIE17Vk';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    // optional: specify debug options or local storage
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Smart Task Management',
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
