// lib/screens/about_us_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color bgColor = const Color(0xFFE9F5E9);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('About Us', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionCard(
            title: 'Our Mission',
            content: 'To simplify healthcare access by connecting patients with trusted doctors and hospitals seamlessly through technology. We believe your time is precious, and getting quality healthcare shouldn\'t be a hassle.',
          ),
          const SizedBox(height: 24),
          Text(
            'Meet Our Founders',
            style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _buildFounderProfile(
            imagePath: 'assets/team/founder_one.png',
            name: 'Founder One',
            title: 'CEO & Visionary',
          ),
          const SizedBox(height: 16),
          _buildFounderProfile(
            imagePath: 'assets/team/founder_two.png',
            name: 'Founder Two',
            title: 'CTO & Lead Developer',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required String content}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
            const SizedBox(height: 12),
            Text(content, style: GoogleFonts.lato(fontSize: 15, height: 1.6, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildFounderProfile({required String imagePath, required String name, required String title}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundImage: AssetImage(imagePath),
              onBackgroundImageError: (_, __) {}, // Gracefully handle if image is missing
              backgroundColor: const Color(0xFFE9F5E9),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(title, style: GoogleFonts.lato(color: Colors.black54)),
              ],
            )
          ],
        ),
      ),
    );
  }
}