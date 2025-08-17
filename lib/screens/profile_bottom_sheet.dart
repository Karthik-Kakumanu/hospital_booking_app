// lib/screens/profile_bottom_sheet.dart (UPDATED)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

// --- NEW IMPORTS FOR NAVIGATION ---
import 'my_details_screen.dart';
import 'settings_screen.dart';
import 'language_screen.dart';


class ProfileBottomSheet extends StatelessWidget {
  const ProfileBottomSheet({super.key});

  // --- HELPER METHOD FOR NAVIGATION ---
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).pop(); // Close the bottom sheet first
    // Use a small delay to allow the sheet to animate away smoothly
    Future.delayed(const Duration(milliseconds: 200), () {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;

    // Theme colors matching HomeScreen
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color darkTextColor = const Color(0xFF1F2E2A);
    final Color lightTextColor = Colors.black54;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), // Added bottom padding
      decoration: const BoxDecoration(
        color: Color(0xFFF4F7F6),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Wrap(
        runSpacing: 10,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: primaryColor.withOpacity(0.1),
                child: Text(
                  user?.name?.substring(0, 1).toUpperCase() ?? 'U',
                  style: GoogleFonts.montserrat(
                    color: primaryColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Valued User',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkTextColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.phone ?? 'No phone number',
                      style: GoogleFonts.lato(
                        fontSize: 14,
                        color: lightTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32, thickness: 1),

          // --- MODIFIED MENU ITEMS ---
          _buildProfileOption(
            context,
            icon: Icons.person_outline,
            title: 'My Details',
            onTap: () => _navigateTo(context, const MyDetailsScreen()),
          ),
          _buildProfileOption(
            context,
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () => _navigateTo(context, const SettingsScreen()),
          ),
          _buildProfileOption(
            context,
            icon: Icons.language_outlined,
            title: 'Language',
            onTap: () => _navigateTo(context, const LanguageScreen()),
          ),
          const SizedBox(height: 20),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              label: const Text('Logout'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the sheet before logging out
                authProvider.logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1B5E20)),
      title: Text(
        title,
        style: GoogleFonts.lato(
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1F2E2A),
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}