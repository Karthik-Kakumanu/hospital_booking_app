import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/patient_app_screen.dart';
import 'services/demo_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
  } catch (_) {
    // The review build remains usable when the Firebase project is unavailable.
  }
  runApp(MediKonnApp(firebaseReady: firebaseReady));
}

class MediKonnApp extends StatefulWidget {
  final bool firebaseReady;

  const MediKonnApp({super.key, required this.firebaseReady});

  @override
  State<MediKonnApp> createState() => _MediKonnAppState();
}

class _MediKonnAppState extends State<MediKonnApp> {
  final DemoDataService _data = DemoDataService();
  bool _demoMode = false;
  User? _authenticatedUser;
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.firebaseReady) {
      _authSubscription =
          FirebaseAuth.instance.authStateChanges().listen((user) {
        if (mounted) setState(() => _authenticatedUser = user);
      });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _enterDemo() => setState(() => _demoMode = true);

  Future<void> _logout() async {
    if (widget.firebaseReady) await FirebaseAuth.instance.signOut();
    if (mounted) {
      setState(() {
        _demoMode = false;
        _authenticatedUser = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediKonn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B8F83)),
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
        useMaterial3: true,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: _demoMode
          ? PatientAppScreen(data: _data, demoMode: true, onLogout: _logout)
          : _authenticatedUser != null
              ? PatientAppScreen(
                  data: _data, demoMode: false, onLogout: _logout)
              : AuthScreen(
                  firebaseReady: widget.firebaseReady,
                  onDemoMode: _enterDemo,
                  onAuthenticated: (_) => setState(() {}),
                ),
    );
  }
}
