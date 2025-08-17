// lib/screens/booking/confirmation_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/doctor_model.dart';
import '../../models/hospital_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import 'payment_screen.dart';

class PatientDetails {
  final String name;
  final String phone;
  final int age;
  final String gender;

  PatientDetails({
    required this.name,
    required this.phone,
    required this.age,
    required this.gender,
  });
}

class ConfirmationScreen extends StatefulWidget {
  final HospitalModel hospital;
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedTimeSlot;

  const ConfirmationScreen({
    super.key,
    required this.hospital,
    required this.doctor,
    required this.selectedDate,
    required this.selectedTimeSlot,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

enum BookingFor { myself, others }

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  BookingFor _bookingChoice = BookingFor.myself;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  String? _selectedGender;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return 0;
    DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;
    if (currentDate.month < birthDate.month ||
        (currentDate.month == birthDate.month && currentDate.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final fee = widget.doctor.fee ?? 150;
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color bgColor = const Color(0xFFF1F8E9);
    final Color darkTextColor = const Color(0xFF1F2E2A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Confirm Booking', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          _buildSectionHeader('Appointment Details'),
          _buildDetailsCard(context, primaryColor, darkTextColor),
          const SizedBox(height: 24),
          _buildSectionHeader('Patient Information'),
          _buildPatientSelection(user, darkTextColor),
          const SizedBox(height: 24),
          _buildSectionHeader('Payment Summary'),
          _buildPaymentSummaryCard(fee, primaryColor, darkTextColor),
        ].animate(interval: 100.ms).fadeIn(duration: 400.ms).slideX(begin: 0.1),
      ),
      bottomNavigationBar: _buildProceedButton(context, primaryColor, user),
    );
  }

  Widget _buildPatientSelection(UserModel? user, Color darkTextColor) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: RadioListTile<BookingFor>(title: Text('For Myself', style: GoogleFonts.lato()), value: BookingFor.myself, groupValue: _bookingChoice, onChanged: (v) => setState(() => _bookingChoice = v!), activeColor: const Color(0xFF1B5E20))),
            Expanded(child: RadioListTile<BookingFor>(title: Text('For Others', style: GoogleFonts.lato()), value: BookingFor.others, groupValue: _bookingChoice, onChanged: (v) => setState(() => _bookingChoice = v!), activeColor: const Color(0xFF1B5E20))),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _bookingChoice == BookingFor.myself ? _buildPatientDisplayCard(user, darkTextColor) : _buildPatientFormCard(),
        ),
      ],
    );
  }

  Widget _buildPatientDisplayCard(UserModel? user, Color darkTextColor) {
    final age = _calculateAge(user?.dob);
    return Card(
      key: const ValueKey('myselfCard'),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow('Name', user?.name ?? 'N/A'),
            const Divider(height: 20),
            _buildInfoRow('Phone', user?.phone ?? 'N/A'),
            const Divider(height: 20),
            _buildInfoRow('Age', age > 0 ? '$age years' : 'N/A'),
            const Divider(height: 20),
            _buildInfoRow('Gender', user?.gender ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientFormCard() {
    return Card(
      key: const ValueKey('othersCard'),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Patient\'s Full Name', icon: Icon(Icons.person_outline_rounded)), validator: (v) => (v == null || v.isEmpty) ? 'Please enter a name' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Patient\'s Phone Number', icon: Icon(Icons.phone_outlined)), keyboardType: TextInputType.phone, validator: (v) => (v == null || v.isEmpty) ? 'Please enter a phone number' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age', icon: Icon(Icons.cake_outlined)), keyboardType: TextInputType.number, validator: (v) { if (v == null || v.isEmpty) return 'Please enter age'; if (int.tryParse(v) == null) return 'Please enter a valid number'; return null; }),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(labelText: 'Gender', icon: Icon(Icons.wc_rounded)),
                items: ['Male', 'Female', 'Other'].map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
                onChanged: (newValue) => setState(() => _selectedGender = newValue),
                validator: (value) => value == null ? 'Please select a gender' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Padding _buildProceedButton(BuildContext context, Color primaryColor, UserModel? user) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.security_rounded, color: Colors.white),
        label: Text('Proceed to Pay', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
        onPressed: () {
          PatientDetails patientDetails;
          if (_bookingChoice == BookingFor.others) {
            if (!_formKey.currentState!.validate()) return;
            patientDetails = PatientDetails(
              name: _nameController.text,
              phone: _phoneController.text,
              age: int.parse(_ageController.text),
              gender: _selectedGender!,
            );
          } else {
            patientDetails = PatientDetails(
              name: user?.name ?? 'N/A',
              phone: user?.phone ?? 'N/A',
              age: _calculateAge(user?.dob),
              gender: user?.gender ?? 'N/A',
            );
          }
          Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen(hospital: widget.hospital, doctor: widget.doctor, selectedDate: widget.selectedDate, selectedTimeSlot: widget.selectedTimeSlot, patientDetails: patientDetails)));
        },
        style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }

  Text _buildSectionHeader(String title) => Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black54));
  Card _buildDetailsCard(BuildContext context, Color primaryColor, Color darkTextColor) => Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(16.0), child: Column(children: [_buildDetailRow(context, icon: Icons.local_hospital_rounded, label: 'Hospital', value: widget.hospital.name, valueColor: primaryColor), const Divider(height: 24), _buildDetailRow(context, icon: Icons.person_search_rounded, label: 'Doctor', value: 'Dr. ${widget.doctor.name}', valueColor: darkTextColor), const Divider(height: 24), _buildDetailRow(context, icon: Icons.calendar_today_rounded, label: 'Date & Time', value: '${DateFormat('EEEE, dd MMMM yyyy').format(widget.selectedDate)} at ${widget.selectedTimeSlot}', valueColor: darkTextColor)])));

  // --- THIS METHOD HAS BEEN MODIFIED ---
  Card _buildPaymentSummaryCard(int fee, Color primaryColor, Color darkTextColor) {
    // 1. Define the booking fee as a variable for easy changes
    const int bookingFee = 20;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow('Consultation Fee', '₹$fee'),
            const Divider(height: 20),
            // 2. Use the variable here for the display
            _buildInfoRow('Booking Fee', '₹$bookingFee'),
            const Divider(height: 20, thickness: 1.5),
            // 3. Use the variable here for the total calculation
            _buildInfoRow('Total Amount', '₹${fee + bookingFee}', isTotal: true, color: primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, {required IconData icon, required String label, required String value, required Color valueColor}) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: const Color(0xFF4CAF50), size: 22), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: GoogleFonts.lato(color: Colors.black54, fontSize: 13)), const SizedBox(height: 4), Text(value, style: GoogleFonts.montserrat(color: valueColor, fontSize: 15, fontWeight: FontWeight.w600))]))]);
  Widget _buildInfoRow(String label, String value, {bool isTotal = false, Color? color}) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: GoogleFonts.lato(fontSize: isTotal ? 16 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: isTotal ? color : Colors.black54)), Text(value, style: GoogleFonts.poppins(fontSize: isTotal ? 18 : 15, fontWeight: FontWeight.w600, color: color ?? const Color(0xFF1F2E2A)))]);
}