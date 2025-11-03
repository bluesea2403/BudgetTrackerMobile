// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/auth_wrapper.dart';
import 'providers/theme_provider.dart';
import 'screens/onboarding_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  // Đảm bảo Flutter và Firebase được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Kiểm tra xem đã xem onboarding chưa
  final prefs = await SharedPreferences.getInstance();
  // Dùng key mà chúng ta đã định nghĩa trong OnboardingScreen
  final bool hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      // Truyền kết quả kiểm tra vào MyApp
      child: MyApp(hasSeenOnboarding: hasSeenOnboarding),
    ),
  );
}

class MyApp extends StatelessWidget {
  // Nhận kết quả
  final bool hasSeenOnboarding;
  const MyApp({super.key, required this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Budget Tracker',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            brightness: Brightness.light,
            textTheme: GoogleFonts.latoTextTheme( 
              ThemeData(brightness: Brightness.light).textTheme,
            ),
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.blue,
            brightness: Brightness.dark,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
            appBarTheme: const AppBarTheme(
              color: Color(0xFF1E1E1E),
            ),
            textTheme: GoogleFonts.latoTextTheme(
              ThemeData(brightness: Brightness.dark).textTheme,
            ),
          ),
          themeMode: themeProvider.themeMode,
          
          // Quyết định màn hình đầu tiên
          home: hasSeenOnboarding
              ? const AuthWrapper() 
              : const OnboardingScreen(), 
        );
      },
    );
  }
}