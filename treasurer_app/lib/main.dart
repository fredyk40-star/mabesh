import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/gmpc_theme.dart';
import 'features/auth/landing_video_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConstants.hasSupabaseConfig) {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      publishableKey: AppConstants.supabaseAnonKey,
    );
  }

  runApp(const GmpcApp());
}

class GmpcApp extends StatelessWidget {
  const GmpcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: gmpcTheme(),
      home: const LandingVideoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
