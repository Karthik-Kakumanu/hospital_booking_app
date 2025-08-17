import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/doctor_model.dart';
import '../../models/hospital_model.dart';
import '../../models/slot_data_model.dart';
import '../../providers/data_provider.dart';
import 'confirmation_screen.dart'; // Navigate to the next step

class BookingScreen extends StatefulWidget {
  final HospitalModel hospital;
  final DoctorModel doctor;

  const BookingScreen({
    super.key,
    required this.hospital,
    required this.doctor,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedTimeSlot;

  SlotDataModel? _slotData;
  bool _isLoadingSlots = false;
  String? _messageForUser;

  final Color _primaryColor = const Color(0xFF1B5E20);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _bgColor = const Color(0xFFF1F8E9);
  final Color _white = Colors.white;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    _focusedDay = _selectedDay!;
    _fetchScheduleForDay(_selectedDay!);
  }

  Future<void> _fetchScheduleForDay(DateTime day) async {
    setState(() {
      _isLoadingSlots = true;
      _slotData = null;
      _messageForUser = null;
      _selectedTimeSlot = null;
    });

    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final slots = await dataProvider.fetchSlotData(widget.hospital.id, day);

      if (mounted) {
        setState(() {
          _slotData = slots;
          if (_slotData!.availableSlots.isEmpty) {
            _messageForUser = "No slots available for this day. Please select another date.";
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _messageForUser = "An error occurred fetching the schedule.");
      }
    } finally {
      if (mounted) setState(() => _isLoadingSlots = false);
    }
  }

  void _onSlotSelected(String slot) {
    setState(() {
      if (_selectedTimeSlot == slot) {
        _selectedTimeSlot = null;
      } else {
        _selectedTimeSlot = slot;
      }
    });
  }

  void _navigateToConfirmation() {
    if (_selectedDay == null || _selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a date and time slot.'),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmationScreen(
          hospital: widget.hospital,
          doctor: widget.doctor,
          selectedDate: _selectedDay!,
          selectedTimeSlot: _selectedTimeSlot!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Text('Book Appointment', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: _primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 24),
            _buildStepHeader("1. Select a Date"),
            const SizedBox(height: 8),
            _buildCalendar(),
            const SizedBox(height: 24),
            _buildStepHeader("2. Select an Available Time"),
            const SizedBox(height: 12),
            _buildSlotsSection(),
          ],
        ),
      ),
      bottomNavigationBar: _buildContinueButton(),
    );
  }

  Widget _buildStepHeader(String title) {
    return Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: _primaryColor));
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      shadowColor: _primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.hospital.name, style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryColor)),
            const SizedBox(height: 8),
            Text('With Dr. ${widget.doctor.name}', style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w600, color: _accentColor)),
            const SizedBox(height: 4),
            Text(widget.doctor.specialty, style: GoogleFonts.lato(fontSize: 14, color: Colors.black54)),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2);
  }

  Widget _buildCalendar() {
    return Card(
      elevation: 4,
      shadowColor: _primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: TableCalendar(
        focusedDay: _focusedDay,
        firstDay: DateTime.now(),
        lastDay: DateTime.now().add(const Duration(days: 90)),
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          _fetchScheduleForDay(selectedDay);
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        calendarStyle: CalendarStyle(
          selectedDecoration: BoxDecoration(color: _primaryColor, shape: BoxShape.circle),
          todayDecoration: BoxDecoration(color: _accentColor.withOpacity(0.5), shape: BoxShape.circle),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildSlotsSection() {
    if (_isLoadingSlots) return _buildSlotsLoadingShimmer();
    if (_messageForUser != null) return _buildInfoMessage(_messageForUser!);
    if (_slotData == null || _slotData!.availableSlots.isEmpty) {
      return _buildInfoMessage("No available slots for this day. Please pick another date.");
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _slotData!.availableSlots.map((slot) {
        final isSelected = _selectedTimeSlot == slot;
        return ChoiceChip(
          label: Text(slot),
          selected: isSelected,
          onSelected: (_) => _onSlotSelected(slot),
          labelStyle: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? _white : _primaryColor,
          ),
          selectedColor: _primaryColor,
          backgroundColor: _white,
          shape: StadiumBorder(side: BorderSide(color: _accentColor)),
          elevation: isSelected ? 3 : 1,
        );
      }).toList(),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildSlotsLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: List.generate(8, (_) => Chip(label: Container(width: 70, height: 20, color: _white))),
      ),
    );
  }

  Widget _buildInfoMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.lato(color: Colors.grey.shade700, fontStyle: FontStyle.italic),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildContinueButton() {
    final bool isEnabled = _selectedDay != null && _selectedTimeSlot != null;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: isEnabled ? _navigateToConfirmation : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: _white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          disabledBackgroundColor: Colors.grey.shade400,
        ),
        child: Text('Book Appointment', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    ).animate().slideY(begin: 1.0, duration: 500.ms, curve: Curves.easeOut);
  }
}