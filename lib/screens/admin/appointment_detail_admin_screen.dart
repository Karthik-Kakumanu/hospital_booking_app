// lib/screens/admin/appointment_detail_admin_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:hospital_booking_app/models/appointment_model.dart';

// Import the screen we will navigate to
import 'create_prescription_screen.dart';

class AppointmentDetailAdminScreen extends StatelessWidget {
  final AppointmentModel appointment;

  const AppointmentDetailAdminScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color accentColor = const Color(0xFF4CAF50);
    final Color bgColor = const Color(0xFFF4F7F6);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Appointment Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Patient Details Card
          _buildSectionCard(
            title: 'Patient Information',
            icon: Icons.person_rounded,
            color: accentColor,
            children: [
              _buildDetailRow('Name:', appointment.userName),
              _buildDetailRow('Phone:', appointment.userPhone),
              _buildDetailRow('Age:', '${appointment.patientAge} years'),
              _buildDetailRow('Gender:', appointment.patientGender),
            ],
          ),
          const SizedBox(height: 20),
          // Appointment Details Card
          _buildSectionCard(
            title: 'Booking Details',
            icon: Icons.calendar_today_rounded,
            color: accentColor,
            children: [
              _buildDetailRow('Appointment ID:', appointment.id, isId: true),
              _buildDetailRow('Date:', DateFormat('EEEE, dd MMMM yyyy').format(appointment.appointmentDate)),
              _buildDetailRow('Time Slot:', appointment.timeSlot),
              _buildDetailRow('Doctor:', 'Dr. ${appointment.doctorName}'),
              _buildDetailRow('Specialty:', appointment.specialty),
              _buildDetailRow('Consultation Fee:', '₹${appointment.fee}'),
            ],
          ),
        ],
      ),
      // This button now correctly navigates to the CreatePrescriptionScreen
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CreatePrescriptionScreen(appointment: appointment)),
          );
        },
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Issue E-Prescription'),
        backgroundColor: primaryColor,
      ),
    );
  }

  // Helper widget for a styled section card
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2E2A),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  // Helper widget for a key-value pair row
  Widget _buildDetailRow(String label, String value, {bool isId = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.lato(color: Colors.black54, fontSize: 14),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.lato(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isId ? Colors.blueGrey : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}