// lib/screens/auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'city_selection.dart'; // <-- FIX: Import the correct screen file

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: _buildScreen(context, authProvider),
    );
  }

  Widget _buildScreen(BuildContext context, AuthProvider authProvider) {
    if (authProvider.isLoggedIn) {
      if (authProvider.selectedCity != null && authProvider.selectedCity!.isNotEmpty) {
        return const HomeScreen(key: ValueKey('HomeScreen'));
      } else {
        return const CitySelectionScreen(key: ValueKey('CitySelectionScreen'));
      }
    } else {
      return const LoginScreen(key: ValueKey('LoginScreen'));
    }
  }
}