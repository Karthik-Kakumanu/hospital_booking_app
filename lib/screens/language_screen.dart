// lib/screens/language_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFE9F5E9),
      appBar: AppBar(
        title: Text('Language', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // NOTE: For full translation, every string in your app would need to be
          // replaced with a lookup, e.g., AppLocalizations.of(context)!.english
          _buildLanguageOption(
            context: context,
            title: 'English',
            locale: const Locale('en'),
            currentLocale: languageProvider.currentLocale,
          ),
          _buildLanguageOption(
            context: context,
            title: 'हिन्दी (Hindi)',
            locale: const Locale('hi'),
            currentLocale: languageProvider.currentLocale,
          ),
          _buildLanguageOption(
            context: context,
            title: 'తెలుగు (Telugu)',
            locale: const Locale('te'),
            currentLocale: languageProvider.currentLocale,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String title,
    required Locale locale,
    required Locale currentLocale,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: RadioListTile<Locale>(
        title: Text(title, style: GoogleFonts.lato()),
        value: locale,
        groupValue: currentLocale,
        onChanged: (Locale? value) {
          if (value != null) {
            Provider.of<LanguageProvider>(context, listen: false).changeLanguage(value);
          }
        },
        activeColor: const Color(0xFF1B5E20),
      ),
    );
  }
}