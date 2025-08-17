// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart'; // Import ThemeProvider

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ... initState, _getAppVersion, _showLogoutDialog are perfect and unchanged ...
  String _appVersion = '...';

  @override
  void initState() {
    super.initState();
    _getAppVersion();
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _appVersion = 'Version ${packageInfo.version} (${packageInfo.buildNumber})');
  }

  void _showLogoutDialog(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Logout'), content: const Text('Are you sure you want to log out?'), actions: [
      TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop()),
      FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), child: const Text('Logout'), onPressed: () {
        Navigator.of(ctx).pop();
        authProvider.logout();
      }),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    // ... user, colors, etc. are perfect and unchanged ...
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final primaryColor = const Color(0xFF1B5E20);
    final themeProvider = Provider.of<ThemeProvider>(context); // Get theme provider

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Use theme color
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          if (user != null) _buildUserProfileHeader(user.name ?? 'Guest', user.phone, primaryColor),
          const SizedBox(height: 20),

          _buildSectionHeader('Appearance'),
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: Text('Dark Mode', style: GoogleFonts.lato()),
              secondary: const Icon(Icons.brightness_6_outlined),
              value: themeProvider.isDarkMode, // <-- Connect to provider
              onChanged: (value) {
                // <-- Connect to provider
                Provider.of<ThemeProvider>(context, listen: false).toggleTheme(value);
              },
            ),
          ),

          _buildSectionHeader('Danger Zone'),
          Card(
            elevation: 0.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: _buildDangerousActionTile(Icons.logout, 'Logout', () => _showLogoutDialog(context)),
          ),

          const SizedBox(height: 40),
          Center(child: Text(_appVersion, style: GoogleFonts.lato(color: Colors.grey.shade600, fontSize: 12))),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ... _buildUserProfileHeader and other helpers are perfect and unchanged ...
  Widget _buildUserProfileHeader(String name, String phone, Color color) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        CircleAvatar(radius: 30, backgroundColor: color, child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'G', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1F2E2A))),
          Text(phone, style: GoogleFonts.lato(fontSize: 14, color: Colors.black54)),
        ]),
      ]),
    );
  }

  Padding _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 16.0),
      child: Text(title.toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.grey.shade700, fontSize: 12, letterSpacing: 0.5)),
    );
  }
  ListTile _buildDangerousActionTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.red.shade700),
      title: Text(title, style: GoogleFonts.lato(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
      onTap: onTap,
    );
  }
}