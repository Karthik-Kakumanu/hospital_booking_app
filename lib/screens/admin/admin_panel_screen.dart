import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/appointment_model.dart';
import '../../providers/admin_provider.dart';
import 'appointment_detail_admin_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final hospitalName = adminProvider.currentAdmin?.hospital.name ?? 'Admin Panel';

    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.1),
          title: Text(hospitalName, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: const Color(0xFF333333))),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              onPressed: () {
                Provider.of<AdminProvider>(context, listen: false).logout();
                Navigator.of(context).pushNamedAndRemoveUntil('/admin-login', (route) => false);
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: const Color(0xFF2E7D32),
            labelColor: const Color(0xFF2E7D32),
            unselectedLabelColor: Colors.grey.shade600,
            tabs: const [
              Tab(icon: Icon(Icons.view_list_rounded), text: 'View Bookings'),
              Tab(icon: Icon(Icons.edit_calendar_rounded), text: 'Set Schedule'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ViewBookingsView(),
            SetScheduleView(),
          ],
        ),
      ),
    );
  }
}

class SetScheduleView extends StatefulWidget {
  const SetScheduleView({super.key});
  @override
  State<SetScheduleView> createState() => _SetScheduleViewState();
}

class _SetScheduleViewState extends State<SetScheduleView> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  TimeOfDay _startTime = const TimeOfDay(hour: 11, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 15, minute: 0);
  final _durationController = TextEditingController(text: '15');
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  final Set<DateTime> _scheduledDays = {};
  bool _isFetchingSchedules = true;
  final Color _darkGreen = const Color(0xFF2E7D32);
  final Color _lightGreenHighlight = const Color(0xFFC5E1A5);
  final Color _errorColor = const Color(0xFFD32F2F);
  final Color _textColor = const Color(0xFF333333);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime.utc(now.year, now.month, now.day);
    _focusedDay = _selectedDay;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchScheduledDays();
    });
  }

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _fetchScheduledDays() async {
    final admin = Provider.of<AdminProvider>(context, listen: false).currentAdmin;
    if (admin == null) return;
    setState(() => _isFetchingSchedules = true);
    try {
      final snapshot = await _firestore.collection('schedules').where('hospitalId', isEqualTo: admin.hospital.id).get();
      final scheduledDates = snapshot.docs.map((doc) {
        final date = (doc.data()['date'] as Timestamp).toDate();
        return DateTime.utc(date.year, date.month, date.day);
      }).toSet();
      if (mounted) setState(() { _scheduledDays.clear(); _scheduledDays.addAll(scheduledDates); });
    } catch (e) {
      if (mounted) _showSnackBar('Could not fetch existing schedules: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isFetchingSchedules = false);
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) => '${tod.hour.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')}';

  Future<void> _updateSchedule() async {
    final admin = Provider.of<AdminProvider>(context, listen: false).currentAdmin;
    if (admin == null || admin.hospital.id.isEmpty) {
      _showSnackBar('Error: Hospital ID is missing. Please log in again.', isError: true);
      return;
    }
    final slotDuration = int.tryParse(_durationController.text.trim());
    if (slotDuration == null || slotDuration <= 0) {
      _showSnackBar('Please enter a valid slot duration.', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final docId = '${admin.hospital.id}_${DateFormat('yyyy-MM-dd').format(_selectedDay)}';
      final scheduleData = {
        'hospitalId': admin.hospital.id,
        'hospitalName': admin.hospital.name,
        'date': Timestamp.fromDate(_selectedDay),
        'startTime': _formatTimeOfDay(_startTime),
        'endTime': _formatTimeOfDay(_endTime),
        'slotDuration': slotDuration,
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      };
      await _firestore.collection('schedules').doc(docId).set(scheduleData);
      _showSnackBar('Schedule updated successfully!', isError: false);
      setState(() => _scheduledDays.add(DateTime.utc(_selectedDay.year, _selectedDay.month, _selectedDay.day)));
    } catch (e) {
      _showSnackBar('An unexpected error occurred: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: isError ? _errorColor : _darkGreen,
    ));
  }

  Future<void> _selectTime({required bool isStart}) async {
    final initialTime = isStart ? _startTime : _endTime;
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: initialTime);
    if (picked != null) {
      setState(() => isStart ? _startTime = picked : _endTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCalendar(),
          const SizedBox(height: 24),
          _buildScheduleControls(),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  Widget _buildCalendar() {
    final today = DateTime.now();
    final todayUtc = DateTime.utc(today.year, today.month, today.day);

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          TableCalendar(
            focusedDay: _focusedDay,
            firstDay: today,
            lastDay: today.add(const Duration(days: 365 * 2)),
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            enabledDayPredicate: (day) {
              return !day.isBefore(todayUtc);
            },
            onDaySelected: (selectedDay, focusedDay) {
              if (selectedDay.isBefore(todayUtc)) {
                _showSnackBar("Cannot select or modify a past date.", isError: true);
                return;
              }
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _fetchScheduledDays();
            },
            headerStyle: HeaderStyle(
              titleCentered: true,
              titleTextStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 16),
              formatButtonVisible: false,
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final isScheduled = _scheduledDays.contains(DateTime.utc(day.year, day.month, day.day));
                if (isScheduled && !isSameDay(day, _selectedDay)) {
                  return Center(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: _lightGreenHighlight.withOpacity(0.8),
                      child: Text('${day.day}', style: TextStyle(color: _darkGreen, fontWeight: FontWeight.bold)),
                    ),
                  );
                }
                return null;
              },
            ),
            calendarStyle: CalendarStyle(
              disabledTextStyle: TextStyle(color: Colors.grey.shade400, decoration: TextDecoration.lineThrough),
              selectedDecoration: BoxDecoration(color: _darkGreen, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: _darkGreen.withOpacity(0.3), shape: BoxShape.circle),
            ),
          ),
          if (_isFetchingSchedules)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.7),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScheduleControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Set Clinic Hours for ${DateFormat.yMMMMd().format(_selectedDay)}",
          style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
        ),
        const SizedBox(height: 20),
        _buildTimeRow(label: "Start Time", time: _startTime, onTap: () => _selectTime(isStart: true)),
        const SizedBox(height: 16),
        _buildTimeRow(label: "End Time", time: _endTime, onTap: () => _selectTime(isStart: false)),
        const SizedBox(height: 16),
        TextFormField(
          controller: _durationController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Slot Duration (in minutes)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _darkGreen, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _updateSchedule,
            style: ElevatedButton.styleFrom(
              backgroundColor: _darkGreen,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                : const Text('Save Schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeRow({required String label, required TimeOfDay time, required VoidCallback onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.lato(color: _textColor.withOpacity(0.7))),
            const SizedBox(height: 4),
            Text(time.format(context), style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w600, color: _textColor)),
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
}

class ViewBookingsView extends StatefulWidget {
  const ViewBookingsView({super.key});
  @override
  State<ViewBookingsView> createState() => _ViewBookingsViewState();
}

class _ViewBookingsViewState extends State<ViewBookingsView> {
  Future<List<AppointmentModel>>? _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAppointments();
    });
  }

  void _fetchAppointments() {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final future = adminProvider.fetchAppointmentsForHospital();
    setState(() {
      _appointmentsFuture = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<AppointmentModel>>(
        future: _appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error fetching bookings: ${snapshot.error}'));
          }
          final appointments = snapshot.data;
          if (appointments == null || appointments.isEmpty) {
            return const Center(child: Text('No bookings found.', style: TextStyle(fontSize: 16)))
                .animate()
                .fadeIn(duration: 300.ms);
          }

          appointments.sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));

          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.green.shade100),
                  showCheckboxColumn: false,
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Time')),
                    DataColumn(label: Text('Patient')),
                    DataColumn(label: Text('Doctor')),
                    DataColumn(label: Text('Fee')),
                  ],
                  rows: appointments.map((app) {
                    return DataRow(
                      onSelectChanged: (isSelected) {
                        if (isSelected ?? false) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AppointmentDetailAdminScreen(appointment: app),
                            ),
                          );
                        }
                      },
                      cells: [
                        DataCell(Text(DateFormat.yMMMd().format(app.appointmentDate))),
                        DataCell(Text(app.timeSlot)),
                        DataCell(Text(app.userName)),
                        DataCell(Text('Dr. ${app.doctorName}')),
                        DataCell(Text('₹${app.fee ?? 0}')),
                      ],
                    );
                  }).toList(),
                ).animate().fadeIn(duration: 400.ms),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchAppointments,
        tooltip: 'Refresh Bookings',
        child: const Icon(Icons.refresh),
      ),
    );
  }
}