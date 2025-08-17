import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class ScheduleScreen extends StatefulWidget {
  final String hospitalId;
  final String hospitalName;

  const ScheduleScreen({
    super.key,
    required this.hospitalId,
    required this.hospitalName,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // State Variables
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  final TextEditingController _slotDurationController = TextEditingController();

  // A set to hold days that already have a schedule.
  // We use DateTime.utc to ignore timezones and only compare the date part.
  final Set<DateTime> _scheduledDays = {};

  bool _isLoading = false;
  int _currentViewIndex = 1; // 0: View Bookings, 1: Set Schedule

  // --- Theme Colors from Image ---
  final Color _lightGreenBg = const Color(0xFFF1F8E9); // A light, pale green
  final Color _darkGreen = const Color(0xFF1B5E20);   // Dark green for text and primary elements
  final Color _mediumGreen = const Color(0xFF4CAF50); // Accent green
  final Color _textColor = const Color(0xFF333333);
  final Color _errorColor = const Color(0xFFB00020);  // Error red from the screenshot

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = _focusedDay;

    // Set default values based on the screenshot
    _startTime = const TimeOfDay(hour: 11, minute: 0);
    _endTime = const TimeOfDay(hour: 15, minute: 0);
    _slotDurationController.text = '15';

    // In a real app, you would fetch this from your database
    _fetchScheduledDays();
  }

  @override
  void dispose() {
    _slotDurationController.dispose();
    super.dispose();
  }

  /// In a real app, this function would fetch all dates that have a schedule
  /// for this hospital from Firestore or your backend.
  void _fetchScheduledDays() {
    // For demonstration, we'll mock the data from the screenshot (day 25 is scheduled)
    setState(() {
      // Using UTC ensures that we are only comparing dates, not time or timezone.
      final scheduledDate = DateTime.utc(2025, 7, 25);
      _scheduledDays.add(scheduledDate);
    });
  }

  /// Saves or updates the schedule for the selected day.
  /// This is where we prevent the FormatException by handling data correctly.
  Future<void> _updateSchedule() async {
    if (_selectedDay == null || _startTime == null || _endTime == null) {
      _showSnackBar("Please select a date and set start/end times.", isError: true);
      return;
    }

    // Safely parse the integer for slot duration
    final duration = int.tryParse(_slotDurationController.text.trim());
    if (duration == null || duration <= 0) {
      _showSnackBar("Please enter a valid slot duration.", isError: true);
      return;
    }

    // Validate that end time is after start time
    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
    if (endMinutes <= startMinutes) {
      _showSnackBar("End time must be after start time.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // --- PREVENTION OF FormatException ---
      // The error in your image likely came from trying to parse an ID or an
      // object as if it were a formatted date string.
      // Here, we structure our data cleanly before sending it.

      // 1. Use a consistent, parsable format for the date as a document ID key.
      final dateString = DateFormat('yyyy-MM-dd').format(_selectedDay!);

      // 2. Prepare the data map for Firestore.
      final scheduleData = {
        'date': _selectedDay, // Store as a Timestamp for easy querying
        'startTime': '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}',
        'endTime': '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}',
        'slotDuration': duration,
        'hospitalId': widget.hospitalId,
        'hospitalName': widget.hospitalName,
      };

      // In a real app, you would uncomment this to save to Firestore:
      // await FirebaseFirestore.instance
      //   .collection('schedules')
      //   .doc('${widget.hospitalId}_$dateString') // Creates a unique, predictable ID
      //   .set(scheduleData);

      // Simulate a network call for demonstration
      await Future.delayed(const Duration(seconds: 1));

      // --- Success ---
      _showSnackBar("Schedule updated for ${DateFormat.yMMMMd().format(_selectedDay!)}", isError: false);
      setState(() {
        // Add the newly scheduled day to our set to update the calendar UI
        _scheduledDays.add(DateTime.utc(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day));
        _isLoading = false;
      });

    } catch (e) {
      _showSnackBar("Failed to update schedule. Please try again.", isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: isError ? _errorColor : _darkGreen,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Future<void> _selectTime(BuildContext context, {required bool isStartTime}) async {
    final initialTime = isStartTime ? _startTime : _endTime;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _darkGreen,
              onPrimary: Colors.white,
              surface: _lightGreenBg,
              onSurface: _textColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: _darkGreen),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightGreenBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _textColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.1),
        title: Text(widget.hospitalName, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: _textColor)),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: _textColor.withOpacity(0.7)),
            onPressed: () { /* TODO: Implement logout or account switch */ },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildViewToggler(),
            const SizedBox(height: 16),
            if (_currentViewIndex == 1) _buildSetScheduleView(),
            if (_currentViewIndex == 0) _buildViewBookingsView(),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggler() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildTogglerItem(Icons.list_alt_rounded, 'View Bookings', 0),
          _buildTogglerItem(Icons.edit_calendar_rounded, 'Set Schedule', 1),
        ],
      ),
    );
  }

  Widget _buildTogglerItem(IconData icon, String text, int index) {
    final isSelected = _currentViewIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentViewIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? _lightGreenBg : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isSelected ? _darkGreen : _textColor.withOpacity(0.6)),
              const SizedBox(height: 4),
              Text(
                text,
                style: GoogleFonts.lato(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? _darkGreen : _textColor.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetScheduleView() {
    return Column(
      children: [
        _buildCalendar(),
        const SizedBox(height: 24),
        _buildScheduleControls(),
        const SizedBox(height: 24),
        _buildSaveButton(),
      ],
    );
  }

  Widget _buildViewBookingsView() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Booking view is under construction.',
            style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: TableCalendar(
        focusedDay: _focusedDay,
        firstDay: DateTime.now().subtract(const Duration(days: 365)),
        lastDay: DateTime.now().add(const Duration(days: 365 * 2)),
        calendarFormat: CalendarFormat.month,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        headerStyle: HeaderStyle(
          titleCentered: true,
          titleTextStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 16),
          formatButtonVisible: false,
          leftChevronIcon: Icon(Icons.chevron_left, color: _darkGreen),
          rightChevronIcon: Icon(Icons.chevron_right, color: _darkGreen),
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: _mediumGreen.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: _darkGreen,
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: _mediumGreen,
            shape: BoxShape.circle,
          ),
          // Style for days that have a schedule set
          defaultDecoration: BoxDecoration(shape: BoxShape.circle),
          weekendDecoration: BoxDecoration(shape: BoxShape.circle),
        ),
        calendarBuilders: CalendarBuilders(
          // Custom builder to show a light green circle for scheduled days
          defaultBuilder: (context, day, focusedDay) {
            final isScheduled = _scheduledDays.contains(DateTime.utc(day.year, day.month, day.day));
            if (isScheduled && !isSameDay(day, _selectedDay)) {
              return Center(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _mediumGreen.withOpacity(0.5)
                  ),
                  child: Center(
                    child: Text(
                      '${day.day}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              );
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildScheduleControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Set Clinic Hours for ${DateFormat.yMMMMd().format(_selectedDay ?? DateTime.now())}",
          style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: _textColor),
        ),
        const SizedBox(height: 16),
        _buildTimeRow(
          label: "Start Time",
          time: _startTime,
          onTap: () => _selectTime(context, isStartTime: true),
        ),
        const SizedBox(height: 16),
        _buildTimeRow(
          label: "End Time",
          time: _endTime,
          onTap: () => _selectTime(context, isStartTime: false),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _slotDurationController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Slot Duration (in minutes)',
            labelStyle: GoogleFonts.lato(color: _textColor.withOpacity(0.7)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _darkGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeRow({required String label, TimeOfDay? time, required VoidCallback onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.lato(color: _textColor.withOpacity(0.7))),
            const SizedBox(height: 4),
            Text(
              time?.format(context) ?? 'Not Set',
              style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600, color: _textColor),
            ),
          ],
        ),
        OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: _darkGreen,
            side: BorderSide(color: _darkGreen.withOpacity(0.5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('Change'),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _updateSchedule,
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkGreen,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          shadowColor: _darkGreen.withOpacity(0.4),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
        )
            : Text(
          'Update Schedule',
          style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}