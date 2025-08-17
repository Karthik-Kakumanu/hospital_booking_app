// lib/screens/contact_us_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color bgColor = const Color(0xFFE9F5E9);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Contact Us', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildContactTile(
            icon: Icons.phone_rounded,
            title: 'Customer Support',
            subtitle: '+91 889 792 5715',
            color: primaryColor,
          ),
          const SizedBox(height: 16),
          _buildContactTile(
            icon: Icons.email_rounded,
            title: 'Email Address',
            subtitle: 'support@bookmyopcard.com',
            color: primaryColor,
          ),
          const SizedBox(height: 16),
          _buildContactTile(
            icon: Icons.location_on_rounded,
            title: 'Our Office',
            subtitle: 'Guntur, Andhra Pradesh, India',
            color: primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile({required IconData icon, required String title, required String subtitle, required Color color}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: GoogleFonts.lato()),
      ),
    );
  }
}