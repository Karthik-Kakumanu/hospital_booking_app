// lib/screens/booking/payment_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../models/hospital_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import 'booking_successful_screen.dart';
import 'confirmation_screen.dart'; // This import is necessary for PatientDetails

class PaymentScreen extends StatefulWidget {
  final HospitalModel hospital;
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedTimeSlot;
  final PatientDetails patientDetails;

  const PaymentScreen({
    super.key,
    required this.hospital,
    required this.doctor,
    required this.selectedDate,
    required this.selectedTimeSlot,
    required this.patientDetails,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  int _selectedPaymentMethod = 0;

  Future<void> _processBooking() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Error: User not found. Please log in again."),
          backgroundColor: Colors.redAccent));
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Create the appointment model using ALL the patient details
      final newAppointment = AppointmentModel(
        userId: user.id,
        userName: widget.patientDetails.name,
        userPhone: widget.patientDetails.phone,
        patientAge: widget.patientDetails.age,       // NEW
        patientGender: widget.patientDetails.gender, // NEW
        doctorId: widget.doctor.id,
        doctorName: widget.doctor.name,
        hospitalId: widget.hospital.id,
        hospitalName: widget.hospital.name,
        specialty: widget.doctor.specialty,
        appointmentDate: widget.selectedDate,
        timeSlot: widget.selectedTimeSlot,
        createdAt: Timestamp.now(),
        fee: (widget.doctor.fee ?? 150).toDouble(),
      );

      await Future.delayed(const Duration(seconds: 2));

      await bookingProvider.createAppointment(newAppointment);

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => BookingSuccessfulScreen(appointment: newAppointment)),
              (Route<dynamic> route) => route.isFirst,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Booking Failed: ${e.toString()}"),
            backgroundColor: Colors.redAccent));
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalFee = (widget.doctor.fee ?? 150) + 20;
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color bgColor = const Color(0xFFF1F8E9);
    final Color darkTextColor = const Color(0xFF1F2E2A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Payment', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTotalAmount(totalFee, primaryColor, darkTextColor),
            const SizedBox(height: 24),
            Text('Select Payment Method', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: darkTextColor)),
            const SizedBox(height: 12),
            _buildPaymentOption(title: 'Credit / Debit Card', icon: Icons.credit_card, isSelected: _selectedPaymentMethod == 0, onTap: () => setState(() => _selectedPaymentMethod = 0)),
            const SizedBox(height: 12),
            _buildPaymentOption(title: 'UPI / Netbanking', icon: Icons.account_balance_wallet, isSelected: _selectedPaymentMethod == 1, onTap: () => setState(() => _selectedPaymentMethod = 1)),
            const SizedBox(height: 24),
            Text('This is a mock payment screen. No real payment will be processed.', textAlign: TextAlign.center, style: GoogleFonts.lato(fontStyle: FontStyle.italic, color: Colors.grey.shade600)),
          ].animate(interval: 100.ms).fadeIn(duration: 400.ms),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isProcessing ? null : _processBooking,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            disabledBackgroundColor: Colors.grey.shade400,
          ),
          child: _isProcessing
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
              : Text('Pay Now (₹$totalFee)', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildTotalAmount(int amount, Color primaryColor, Color darkTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: primaryColor.withOpacity(0.3))),
      child: Column(children: [
        Text('Amount Payable', style: GoogleFonts.lato(fontSize: 16, color: darkTextColor)),
        const SizedBox(height: 8),
        Text('₹$amount', style: GoogleFonts.montserrat(fontSize: 40, fontWeight: FontWeight.bold, color: primaryColor)),
      ]),
    );
  }

  Widget _buildPaymentOption({required String title, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return Card(
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? const Color(0xFF4CAF50) : Colors.grey.shade300, width: isSelected ? 2 : 1)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: isSelected ? const Color(0xFF1B5E20) : Colors.grey.shade600),
        title: Text(title, style: GoogleFonts.lato(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50)) : const Icon(Icons.circle_outlined, color: Colors.grey),
      ),
    );
  }
}