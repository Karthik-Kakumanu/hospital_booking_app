// lib/screens/booking/booking_successful_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/appointment_model.dart';

class BookingSuccessfulScreen extends StatelessWidget {
  final AppointmentModel appointment;

  const BookingSuccessfulScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color accentColor = const Color(0xFF4CAF50);
    final Color bgColor = const Color(0xFFF1F8E9);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Lottie.asset(
                'assets/lottie/success_check.json', // Make sure you have this asset
                height: 150,
                repeat: false,
              ),
              const SizedBox(height: 24),
              Text(
                'Booking Confirmed!',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your appointment has been successfully scheduled. A confirmation has been sent to your number.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lato(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              _buildSummaryCard(primaryColor),
              const Spacer(flex: 2),
              ElevatedButton(
                onPressed: () {
                  // This pops all routes until it gets to the first one (usually HomeScreen)
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Back to Home', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () { /* TODO: Navigate to 'My Appointments' screen */ },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: accentColor),
                  foregroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('View My Appointments', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
              )
            ].animate(interval: 150.ms).fadeIn(duration: 500.ms).slideY(begin: 0.5, curve: Curves.easeOutCubic),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(Color primaryColor) {
    return Card(
      elevation: 4,
      shadowColor: primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildSummaryRow('Doctor', 'Dr. ${appointment.doctorName}'),
            const Divider(height: 20),
            _buildSummaryRow('Hospital', appointment.hospitalName),
            const Divider(height: 20),
            _buildSummaryRow(
              'Date & Time',
              '${DateFormat('dd MMMM yyyy').format(appointment.appointmentDate)}, ${appointment.timeSlot}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(color: Colors.black54, fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF1F2E2A)),
          ),
        ),
      ],
    );
  }
}