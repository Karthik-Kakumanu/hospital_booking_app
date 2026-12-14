import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';
import '../services/demo_data_service.dart';

class PatientAppScreen extends StatefulWidget {
  final DemoDataService data;
  final bool demoMode;
  final VoidCallback onLogout;

  const PatientAppScreen({
    super.key,
    required this.data,
    required this.demoMode,
    required this.onLogout,
  });

  @override
  State<PatientAppScreen> createState() => _PatientAppScreenState();
}

class _PatientAppScreenState extends State<PatientAppScreen> {
  int _tab = 0;
  String _query = '';
  String _speciality = 'All';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedTime;

  List<Doctor> get _filteredDoctors {
    return widget.data.doctors.where((doctor) {
      final matchesSpeciality =
          _speciality == 'All' || doctor.speciality == _speciality;
      final searchable =
          '${doctor.name} ${doctor.speciality} ${doctor.hospital}'
              .toLowerCase();
      return matchesSpeciality && searchable.contains(_query.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _home(),
      _findCare(),
      _appointments(),
      _profile(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MediKonn',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _tab = 3),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Find care',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _home() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF0B8F83),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  widget.demoMode
                      ? 'Good morning, Demo Patient'
                      : 'Welcome back',
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              const Text(
                'Your health comes first.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.demoMode
                    ? 'Offline demo mode · synthetic data only'
                    : 'Your authenticated MediKonn session',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Quick actions',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _quickAction(
              Icons.search,
              'Find a doctor',
              () => setState(() => _tab = 1),
            ),
            const SizedBox(width: 12),
            _quickAction(
              Icons.calendar_month,
              'My visits',
              () => setState(() => _tab = 2),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Recommended doctors',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        ...widget.data.doctors.take(3).map(_doctorCard),
      ],
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: const Color(0xFF087F75)),
                const SizedBox(height: 12),
                Text(label,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _findCare() {
    const specialities = [
      'All',
      'Cardiology',
      'General Medicine',
      'Dermatology',
      'Orthopaedics',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'Find care',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text('Search verified doctors and available appointments.'),
        const SizedBox(height: 18),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search doctor, speciality or hospital',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: specialities
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: _speciality == item,
                      onSelected: (_) => setState(() => _speciality = item),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 18),
        ..._filteredDoctors.map(_doctorCard),
      ],
    );
  }

  Widget _doctorCard(Doctor doctor) {
    final initials = doctor.name.replaceAll('Dr. ', '').split(' ').last[0];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFDDF4F0),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Color(0xFF087F75),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doctor.name,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(doctor.speciality),
                      Text(doctor.hospital,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB300), size: 18),
                    Text(doctor.rating.toString()),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(doctor.experience,
                      style: const TextStyle(color: Colors.black54)),
                ),
                OutlinedButton(
                  onPressed: () => _openBooking(doctor),
                  child: const Text('Book visit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBooking(Doctor doctor) async {
    _selectedTime = null;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Book with ${doctor.name}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text('${doctor.speciality} · ${doctor.hospital}'),
                  const SizedBox(height: 18),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('Appointment date'),
                    subtitle: Text(
                        DateFormat('EEE, d MMM yyyy').format(_selectedDate)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null && mounted) {
                        setSheetState(() => _selectedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text('Available time',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: doctor.slots
                        .map(
                          (slot) => ChoiceChip(
                            label: Text(slot),
                            selected: _selectedTime == slot,
                            onSelected: (_) =>
                                setSheetState(() => _selectedTime = slot),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _selectedTime == null
                          ? null
                          : () {
                              try {
                                widget.data.book(
                                  doctor: doctor,
                                  date: _selectedDate,
                                  time: _selectedTime!,
                                );
                                Navigator.of(sheetContext).pop();
                                if (mounted) {
                                  setState(() {});
                                  _showMessage(
                                      'Appointment saved successfully.');
                                }
                              } catch (error) {
                                _showMessage(
                                  error
                                      .toString()
                                      .replaceFirst('Bad state: ', ''),
                                );
                              }
                            },
                      child: const Text('Confirm appointment'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _appointments() {
    final items = widget.data.appointments;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'My appointments',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text('Your upcoming and previous visits in one place.'),
        const SizedBox(height: 20),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.event_available_outlined,
                      size: 42, color: Color(0xFF087F75)),
                  SizedBox(height: 12),
                  Text('No appointments yet',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('Book a doctor to see your visit details here.'),
                ],
              ),
            ),
          ),
        ...items.map(_appointmentCard),
      ],
    );
  }

  Widget _appointmentCard(Appointment appointment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFDDF4F0),
          child: Icon(Icons.calendar_today, color: Color(0xFF087F75)),
        ),
        title: Text(appointment.doctorName,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(
          '${appointment.speciality}\n'
          '${DateFormat('EEE, d MMM yyyy').format(appointment.date)} · '
          '${appointment.time}\n${appointment.hospital}',
        ),
        isThreeLine: true,
        trailing: appointment.status == 'Upcoming'
            ? TextButton(
                onPressed: () {
                  setState(() => widget.data.cancel(appointment));
                  _showMessage('Appointment cancelled.');
                },
                child: const Text('Cancel'),
              )
            : Text(appointment.status,
                style: const TextStyle(color: Colors.black54)),
      ),
    );
  }

  Widget _profile() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text(
          'Profile & settings',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(radius: 28, child: Icon(Icons.person)),
            title: Text(
                widget.demoMode ? 'Demo Patient' : 'Authenticated patient',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(widget.demoMode
                ? 'Offline demo profile · synthetic data'
                : 'Firebase-authenticated profile'),
          ),
        ),
        const SizedBox(height: 18),
        const Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.notifications_none),
                title: Text('Notifications'),
                trailing: Icon(Icons.chevron_right),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.shield_outlined),
                title: Text('Privacy & security'),
                trailing: Icon(Icons.chevron_right),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.help_outline),
                title: Text('Help centre'),
                trailing: Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: Text(widget.demoMode ? 'Exit demo mode' : 'Sign out securely'),
        ),
      ],
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
