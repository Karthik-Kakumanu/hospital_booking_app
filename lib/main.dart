// lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Import ALL your providers
import 'providers/auth_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/data_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/prescription_provider.dart'; // <<<--- 1. ADD THIS IMPORT

// Import screens needed for the auth flow
import 'screens/hospital_splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => PrescriptionProvider()), // <<<--- 2. ADD THIS LINE
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        return MaterialApp(
          title: 'BookMyOPCard',
          debugShowCheckedModeBanner: false,

          // Using your custom theme builder which is great
          theme: _buildThemeData(isDark: false),
          darkTheme: _buildThemeData(isDark: true),
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

          locale: languageProvider.currentLocale,
          supportedLocales: const [
            Locale('en', ''), // English
            Locale('hi', ''), // Hindi
            Locale('te', ''), // Telugu
          ],

          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          home: const HospitalSplashScreen(),
        );
      },
    );
  }

  // Your existing theme builder method (no changes needed here)
  ThemeData _buildThemeData({required bool isDark}) {
    final baseTheme = isDark ? ThemeData.dark() : ThemeData.light();
    final primaryColor = const Color(0xFF1B5E20);
    final accentColor = const Color(0xFF4CAF50);
    final primaryTextColor = isDark ? Colors.white70 : primaryColor;

    return baseTheme.copyWith(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF4F7F6),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primaryColor,
        secondary: accentColor,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
      useMaterial3: true,
      cardTheme: baseTheme.cardTheme.copyWith(
        elevation: 1,
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: baseTheme.appBarTheme.copyWith(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: primaryTextColor),
          titleTextStyle: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: primaryTextColor,
            fontSize: 20,
          )
      ),
    );
  }
}