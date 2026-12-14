import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalScheduleManagementScreen extends StatefulWidget {
  final String hospitalId;
  final String doctorId;

  const HospitalScheduleManagementScreen({
    super.key,
    required this.hospitalId,
    required this.doctorId,
  });

  @override
  State<HospitalScheduleManagementScreen> createState() =>
      _HospitalScheduleManagementScreenState();
}

class _HospitalScheduleManagementScreenState
    extends State<HospitalScheduleManagementScreen> {
  DateTime _date = DateTime.now();
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 0);
  int _slotMinutes = 15;
  bool _saving = false;
  final List<TimeOfDay> _specificStarts = [];

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = d);
  }

  DateTime _toDateTime(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  String _formatTime(DateTime dateTime) =>
      '${dateTime.hour.toString().padLeft(2, '0')}:'
      '${dateTime.minute.toString().padLeft(2, '0')}';

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Map<String, dynamic> _slotMap(DateTime start, DateTime end) => {
        'startTime': _formatTime(start),
        'endTime': _formatTime(end),
        'isBooked': false,
        'patientId': null,
        'patientName': null,
      };

  Future<void> _saveSlots(List<Map<String, dynamic>> slots) async {
    final docId =
        '${widget.hospitalId}_${widget.doctorId}_${_date.toIso8601String().split('T').first}';
    final docRef =
        FirebaseFirestore.instance.collection('schedules').doc(docId);
    await docRef.set({
      'slots': slots,
      'hospitalId': widget.hospitalId,
      'doctorId': widget.doctorId,
      'date': Timestamp.fromDate(DateTime(_date.year, _date.month, _date.day)),
    });
  }

  Future<void> _generateIntervalSlots() async {
    setState(() => _saving = true);
    final startDt = _toDateTime(_date, _start);
    final endDt = _toDateTime(_date, _end);

    final slots = <Map<String, dynamic>>[];
    var cur = startDt;
    final now = DateTime.now();
    while (cur.isBefore(endDt)) {
      final next = cur.add(Duration(minutes: _slotMinutes));
      if (!_isToday(_date) || startDt.isAfter(now) || cur.isAfter(now)) {
        slots.add(_slotMap(cur, next));
      }
      cur = next;
    }

    await _saveSlots(slots);

    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Schedule generated with ${slots.length} slots')),
      );
    }
  }

  Future<void> _addSpecificSlot() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _start,
    );
    if (picked == null) return;
    setState(() {
      _specificStarts.add(picked);
      _specificStarts.sort(
          (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    });
  }

  Future<void> _saveSpecificSlots() async {
    setState(() => _saving = true);
    final now = DateTime.now();
    final slots = _specificStarts
        .map((time) {
          final start = _toDateTime(_date, time);
          final end = start.add(Duration(minutes: _slotMinutes));
          return MapEntry(start, _slotMap(start, end));
        })
        .where((entry) => !_isToday(_date) || entry.key.isAfter(now))
        .map((entry) => entry.value)
        .toList();

    await _saveSlots(slots);

    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Specific schedule saved with ${slots.length} slots')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Schedule Management')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          ListTile(
            title: const Text('Date'),
            subtitle: Text('${_date.toLocal()}'.split(' ')[0]),
            trailing: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _pickDate,
            ),
          ),
          Row(children: [
            Expanded(
              child: ListTile(
                title: const Text('Start'),
                subtitle: Text(_start.format(context)),
                trailing: IconButton(
                  icon: const Icon(Icons.access_time),
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _start);
                    if (t != null) setState(() => _start = t);
                  },
                ),
              ),
            ),
            Expanded(
              child: ListTile(
                title: const Text('End'),
                subtitle: Text(_end.format(context)),
                trailing: IconButton(
                  icon: const Icon(Icons.access_time),
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _end);
                    if (t != null) setState(() => _end = t);
                  },
                ),
              ),
            ),
          ]),
          Row(children: [
            const Text('Slot duration (minutes): '),
            Expanded(
              child: Slider(
                value: _slotMinutes.toDouble(),
                min: 5,
                max: 120,
                divisions: 23,
                label: '$_slotMinutes',
                onChanged: (v) => setState(() => _slotMinutes = v.toInt()),
              ),
            )
          ]),
          Wrap(
            spacing: 8,
            children: _specificStarts
                .map(
                  (time) => Chip(
                    label: Text(time.format(context)),
                    onDeleted: () =>
                        setState(() => _specificStarts.remove(time)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: _saving ? null : _generateIntervalSlots,
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text('Generate Interval Slots'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _saving ? null : _addSpecificSlot,
                child: const Text('Add Specific Slot'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _saving ? null : _saveSpecificSlots,
                child: const Text('Save Specific Slots'),
              ),
            ],
          )
        ]),
      ),
    );
  }
}
