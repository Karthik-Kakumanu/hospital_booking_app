import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:hospital_booking_app/screens/hospital_list.dart';
import 'package:hospital_booking_app/screens/city_selection.dart';

import 'package:hospital_booking_app/providers/auth_provider.dart';
import 'package:hospital_booking_app/screens/profile_bottom_sheet.dart';
import 'package:hospital_booking_app/screens/reviews_screen.dart';
import 'package:hospital_booking_app/screens/contact_us_screen.dart';
import 'package:hospital_booking_app/screens/about_us_screen.dart';
import 'package:hospital_booking_app/widgets/chatbot_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color _bgColor = const Color(0xFFE9F5E9);
  final Color _appBarBgColor = const Color(0xFFA5D6A7);
  final Color _primaryHeaderColor = const Color(0xFF1B5E20);
  final Color _cardBgColor = Colors.white;
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _darkTextColor = const Color(0xFF1F2E2A);
  final Color _lightTextColor = Colors.black54;

  void _navigateToCitySelection() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CitySelectionScreen()),
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileBottomSheet(),
    );
  }

  void _showChatbotSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: const Scaffold(
              backgroundColor: Colors.white,
              body: ChatbotView(),
            ),
          ),
        );
      },
    );
  }

  void _showFeatureNotAvailable() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('This feature is coming soon!', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _darkTextColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onGridItemTap(String label) {
    Widget screen;
    switch (label) {
      case 'Reviews': screen = const ReviewsScreen(); break;
      case 'Contact Us': screen = const ContactUsScreen(); break;
      case 'About Us': screen = const AboutUsScreen(); break;
      default:
        _showFeatureNotAvailable();
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.user?.name ?? 'User';
    final selectedCity = authProvider.selectedCity;
    final bool hasCity = selectedCity != null && selectedCity.isNotEmpty;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: _appBarBgColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.1),
        title: Text('BookMyOPCard', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: _primaryHeaderColor, fontSize: 16)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: Icon(Icons.account_circle, color: _primaryHeaderColor, size: 28),
              onPressed: _showProfileSheet,
              tooltip: 'My Profile',
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          const SizedBox(height: 10),
          _buildWelcomeCard(userName: userName, city: selectedCity, hasCity: hasCity),
          const SizedBox(height: 30),
          // FIX: Unnecessary `!` removed
          _buildSectionHeader('Find Services in ${hasCity ? selectedCity : "your city"}'),
          const SizedBox(height: 16),
          _buildFeatureCard(
            icon: Icons.local_hospital_outlined,
            label: 'Hospitals & Appointments',
            subtitle: 'Book appointments instantly',
            onTap: () {
              if (hasCity) {
                // FIX: Unnecessary `!` removed
                Navigator.push(context, MaterialPageRoute(builder: (_) => HospitalListScreen(selectedCity: selectedCity)));
              }
            },
            isEnabled: hasCity,
          ),
          const SizedBox(height: 12),
          _buildFeatureCard(
            icon: Icons.medical_services_outlined,
            label: 'Specialist Clinics',
            subtitle: 'Coming Soon',
            onTap: _showFeatureNotAvailable,
            isEnabled: false,
          ),
          const SizedBox(height: 30),
          _buildSectionHeader('More Options'),
          const SizedBox(height: 16),
          _buildServiceGrid(),
          const SizedBox(height: 40),
        ].animate(interval: 80.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, curve: Curves.easeOutCubic),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showChatbotSheet,
        backgroundColor: _primaryHeaderColor,
        tooltip: 'AI Health Assistant',
        child: const Icon(Icons.smart_toy_outlined, color: Colors.white), // <-- THIS LINE IS CHANGED
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: _darkTextColor));
  }

  Widget _buildWelcomeCard({required String userName, required String? city, required bool hasCity}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      color: _primaryHeaderColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, $userName!', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.white.withOpacity(0.8), size: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hasCity ? 'Searching for care in $city' : 'Please select a city',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white.withOpacity(0.9)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: _navigateToCitySelection,
              style: TextButton.styleFrom(foregroundColor: _primaryHeaderColor, backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
              child: const Text('Change', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({required IconData icon, required String label, required String subtitle, required VoidCallback onTap, required bool isEnabled}) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      color: _cardBgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        splashColor: _accentColor.withOpacity(0.1),
        highlightColor: _accentColor.withOpacity(0.05),
        child: Opacity(
          opacity: isEnabled ? 1.0 : 0.5,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: _accentColor, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: _darkTextColor)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: GoogleFonts.poppins(fontSize: 11, color: _lightTextColor)),
                    ],
                  ),
                ),
                if (isEnabled) Icon(Icons.arrow_forward_ios_rounded, color: _lightTextColor.withOpacity(0.7), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceGrid() {
    final services = [
      {'icon': Icons.reviews_outlined, 'label': 'Reviews', 'onTap': () => _onGridItemTap('Reviews')},
      {'icon': Icons.phone_in_talk_outlined, 'label': 'Contact Us', 'onTap': () => _onGridItemTap('Contact Us')},
      {'icon': Icons.info_outline, 'label': 'About Us', 'onTap': () => _onGridItemTap('About Us')},
      {'icon': Icons.biotech_outlined, 'label': 'Labs', 'onTap': _showFeatureNotAvailable},
      {'icon': Icons.medication_outlined, 'label': 'Medicine', 'onTap': _showFeatureNotAvailable},
      {'icon': Icons.bloodtype_outlined, 'label': 'Blood Bank', 'onTap': _showFeatureNotAvailable},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return _buildGridItem(service['icon'] as IconData, service['label'] as String, service['onTap'] as VoidCallback);
      },
    );
  }

  Widget _buildGridItem(IconData icon, String label, VoidCallback onTap) {
    return Card(
      elevation: 2,
      color: _cardBgColor,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: _accentColor.withOpacity(0.1),
        highlightColor: _accentColor.withOpacity(0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _accentColor, size: 32),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: _darkTextColor, fontWeight: FontWeight.w500, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}