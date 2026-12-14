import 'package:flutter/material.dart';

import 'admin/hospital_schedule_management_screen.dart';
import 'admin/video_create_e_prescription_screen.dart';
import 'video_e_prescriptions_list_screen.dart';

class MediKonnWebsiteScreen extends StatefulWidget {
  const MediKonnWebsiteScreen({super.key});

  @override
  State<MediKonnWebsiteScreen> createState() => _MediKonnWebsiteScreenState();
}

class _MediKonnWebsiteScreenState extends State<MediKonnWebsiteScreen> {
  int _index = 0;
  String _selectedDoctor = 'Dr. Ananya Rao';
  String _selectedHospital = 'MediKonn City Hospital';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 30);
  bool _bookingConfirmed = false;

  static const _items = [
    _NavItem('Home', Icons.home_outlined),
    _NavItem('Find Care', Icons.local_hospital_outlined),
    _NavItem('Book', Icons.calendar_month_outlined),
    _NavItem('Dashboard', Icons.dashboard_outlined),
    _NavItem('Prescriptions', Icons.description_outlined),
    _NavItem('Admin', Icons.admin_panel_settings_outlined),
  ];

  final _doctors = const [
    _Doctor(
      name: 'Dr. Ananya Rao',
      speciality: 'Cardiology',
      hospital: 'MediKonn City Hospital',
      rating: '4.9',
      nextSlot: 'Today, 6:00 PM',
    ),
    _Doctor(
      name: 'Dr. Vivek Menon',
      speciality: 'General Medicine',
      hospital: 'Greenlife Medical Centre',
      rating: '4.8',
      nextSlot: 'Tomorrow, 10:30 AM',
    ),
    _Doctor(
      name: 'Dr. Priya Shah',
      speciality: 'Dermatology',
      hospital: 'MediKonn Skin Clinic',
      rating: '4.7',
      nextSlot: 'Tomorrow, 2:15 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFA5D6A7),
        title: Row(
          children: [
            Image.asset('assets/images/icon.png', width: 30, height: 30),
            const SizedBox(width: 10),
            const Text('MediKonn', style: TextStyle(color: Color(0xFF1B5E20))),
          ],
        ),
        actions: wide
            ? [
                for (var i = 0; i < _items.length; i++)
                  TextButton.icon(
                    onPressed: () => setState(() => _index = i),
                    icon: Icon(_items[i].icon, size: 18),
                    label: Text(_items[i].label),
                    style: TextButton.styleFrom(
                      foregroundColor: _index == i
                          ? const Color(0xFF0B3D18)
                          : const Color(0xFF1B5E20),
                    ),
                  ),
                const SizedBox(width: 12),
              ]
            : null,
      ),
      drawer: wide
          ? null
          : Drawer(
              child: SafeArea(
                child: ListView(
                  children: [
                    const ListTile(
                      title: Text('MediKonn'),
                      subtitle: Text('Care access workspace'),
                    ),
                    for (var i = 0; i < _items.length; i++)
                      ListTile(
                        leading: Icon(_items[i].icon),
                        title: Text(_items[i].label),
                        selected: _index == i,
                        onTap: () {
                          Navigator.of(context).pop();
                          setState(() => _index = i);
                        },
                      ),
                  ],
                ),
              ),
            ),
      body: IndexedStack(
        index: _index,
        children: [
          _HomePage(onBook: () => setState(() => _index = 2)),
          _FindCarePage(
            doctors: _doctors,
            onBook: (doctor) {
              setState(() {
                _selectedDoctor = doctor.name;
                _selectedHospital = doctor.hospital;
                _index = 2;
              });
            },
          ),
          _BookingPage(
            selectedDoctor: _selectedDoctor,
            selectedHospital: _selectedHospital,
            selectedDate: _selectedDate,
            selectedTime: _selectedTime,
            confirmed: _bookingConfirmed,
            doctors: _doctors,
            onDoctorChanged: (doctor) {
              final match = _doctors.firstWhere((d) => d.name == doctor);
              setState(() {
                _selectedDoctor = match.name;
                _selectedHospital = match.hospital;
                _bookingConfirmed = false;
              });
            },
            onDateChanged: (date) => setState(() {
              _selectedDate = date;
              _bookingConfirmed = false;
            }),
            onTimeChanged: (time) => setState(() {
              _selectedTime = time;
              _bookingConfirmed = false;
            }),
            onConfirm: () => setState(() => _bookingConfirmed = true),
          ),
          _DashboardPage(
            doctor: _selectedDoctor,
            hospital: _selectedHospital,
            date: _selectedDate,
            time: _selectedTime,
            confirmed: _bookingConfirmed,
            onPrescriptions: () => setState(() => _index = 4),
          ),
          const VideoEPrescriptionsListScreen(),
          _AdminPage(onOpen: _open),
        ],
      ),
    );
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _HomePage extends StatelessWidget {
  final VoidCallback onBook;

  const _HomePage({required this.onBook});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          color: const Color(0xFFEFF8EE),
          padding: const EdgeInsets.fromLTRB(24, 42, 24, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _HeroCopy(onBook: onBook)),
                        const SizedBox(width: 32),
                        Expanded(child: _HeroPanel()),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroCopy(onBook: onBook),
                        const SizedBox(height: 24),
                        _HeroPanel(),
                      ],
                    ),
            ),
          ),
        ),
        _StatsBand(),
        const _SectionTitle(
          title: 'Care services',
          subtitle: 'Fast paths for patients, doctors, and hospital admins.',
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: _ResponsiveCards(
            children: [
              _InfoCard(Icons.local_hospital, 'Hospital booking',
                  'Compare hospitals, doctors, timings, and available slots.'),
              _InfoCard(Icons.video_call, 'Video consultation',
                  'Prepare appointments and generate digital prescriptions.'),
              _InfoCard(Icons.picture_as_pdf, 'E-prescriptions',
                  'Access generated PDF prescriptions from the patient view.'),
              _InfoCard(Icons.event_available, 'Schedule control',
                  'Admins can generate interval slots or specific doctor slots.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _FindCarePage extends StatelessWidget {
  final List<_Doctor> doctors;
  final ValueChanged<_Doctor> onBook;

  const _FindCarePage({required this.doctors, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionTitle(
          title: 'Find care',
          subtitle: 'Search-ready doctor and hospital cards for the web flow.',
          compact: true,
        ),
        const Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _FilterChip(label: 'Cardiology'),
            _FilterChip(label: 'General Medicine'),
            _FilterChip(label: 'Dermatology'),
            _FilterChip(label: 'Video consult'),
            _FilterChip(label: 'Available today'),
          ],
        ),
        const SizedBox(height: 20),
        for (final doctor in doctors)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(18),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFD6EBD3),
                child: Text(doctor.name.split(' ').last.substring(0, 1)),
              ),
              title: Text(doctor.name),
              subtitle: Text(
                '${doctor.speciality} - ${doctor.hospital}\nNext slot: ${doctor.nextSlot}',
              ),
              isThreeLine: true,
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rating ${doctor.rating}'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => onBook(doctor),
                      child: const Text('Book'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BookingPage extends StatelessWidget {
  final String selectedDoctor;
  final String selectedHospital;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final bool confirmed;
  final List<_Doctor> doctors;
  final ValueChanged<String> onDoctorChanged;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final VoidCallback onConfirm;

  const _BookingPage({
    required this.selectedDoctor,
    required this.selectedHospital,
    required this.selectedDate,
    required this.selectedTime,
    required this.confirmed,
    required this.doctors,
    required this.onDoctorChanged,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionTitle(
          title: 'Book appointment',
          subtitle:
              'Complete the appointment flow and see the confirmation state.',
          compact: true,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedDoctor,
                    decoration: const InputDecoration(labelText: 'Doctor'),
                    items: doctors
                        .map((d) => DropdownMenuItem(
                              value: d.name,
                              child: Text('${d.name} - ${d.speciality}'),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) onDoctorChanged(value);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    initialValue: selectedHospital,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'Hospital'),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 90)),
                          );
                          if (picked != null) onDateChanged(picked);
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(dateText),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );
                          if (picked != null) onTimeChanged(picked);
                        },
                        icon: const Icon(Icons.access_time),
                        label: Text(selectedTime.format(context)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Patient name',
                      hintText: 'Enter patient name',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Mobile number',
                      hintText: 'Enter contact number',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onConfirm,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Confirm booking'),
                  ),
                  if (confirmed) ...[
                    const SizedBox(height: 16),
                    const _SuccessBanner(
                      text:
                          'Appointment confirmed. Check Dashboard for the booking summary.',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardPage extends StatelessWidget {
  final String doctor;
  final String hospital;
  final DateTime date;
  final TimeOfDay time;
  final bool confirmed;
  final VoidCallback onPrescriptions;

  const _DashboardPage({
    required this.doctor,
    required this.hospital,
    required this.date,
    required this.time,
    required this.confirmed,
    required this.onPrescriptions,
  });

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionTitle(
          title: 'Patient dashboard',
          subtitle: 'A web dashboard view for appointments and care documents.',
          compact: true,
        ),
        _ResponsiveCards(
          children: [
            _MetricCard('Upcoming visits', confirmed ? '1' : '0',
                Icons.event_available),
            const _MetricCard('Documents', '0', Icons.folder_outlined),
            const _MetricCard('Care team', '3', Icons.groups_outlined),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appointment summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                if (confirmed)
                  ListTile(
                    leading: const Icon(Icons.check_circle,
                        color: Color(0xFF1B5E20)),
                    title: Text(doctor),
                    subtitle:
                        Text('$hospital\n$dateText at ${time.format(context)}'),
                    isThreeLine: true,
                    trailing: OutlinedButton(
                      onPressed: onPrescriptions,
                      child: const Text('Prescriptions'),
                    ),
                  )
                else
                  const Text(
                      'No confirmed appointment yet. Book one to see it here.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminPage extends StatelessWidget {
  final ValueChanged<Widget> onOpen;

  const _AdminPage({required this.onOpen});

  static const _sampleAppointment = {
    'appointmentId': 'dev-appointment-001',
    'patientId': 'dev-patient-001',
    'patientName': 'Demo Patient',
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionTitle(
          title: 'Admin workspace',
          subtitle:
              'Hospital operations pages connected to the existing Firebase flows.',
          compact: true,
        ),
        _ResponsiveCards(
          children: [
            _ActionCard(
              icon: Icons.event_note,
              title: 'Manage schedules',
              subtitle: 'Create doctor slots by interval or exact time.',
              action: 'Open',
              onTap: () => onOpen(
                const HospitalScheduleManagementScreen(
                  hospitalId: 'dev-hospital-001',
                  doctorId: 'dev-doctor-001',
                ),
              ),
            ),
            _ActionCard(
              icon: Icons.note_add,
              title: 'Create e-prescription',
              subtitle: 'Generate a prescription PDF for a sample appointment.',
              action: 'Open',
              onTap: () => onOpen(
                const VideoCreateEPrescriptionScreen(
                  appointmentId: 'dev-appointment-001',
                  appointmentData: _sampleAppointment,
                ),
              ),
            ),
            _ActionCard(
              icon: Icons.analytics_outlined,
              title: 'Today overview',
              subtitle: '12 slots, 4 booked, 8 open across demo schedules.',
              action: 'Review',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.local_hospital, color: Color(0xFF1B5E20)),
              title: Text('Live hospital access'),
              subtitle: Text('Book, consult, and manage records.'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.schedule, color: Color(0xFF1B5E20)),
              title: Text('Next available'),
              subtitle: Text('General Medicine - Tomorrow, 10:30 AM'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.verified_user, color: Color(0xFF1B5E20)),
              title: Text('Secure records'),
              subtitle: Text('Firebase-backed prescriptions and scheduling.'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  final VoidCallback onBook;

  const _HeroCopy({required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MediKonn',
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0B3D18),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Book hospitals, consult trusted doctors, manage slots, and access e-prescriptions from one care workspace.',
          style: TextStyle(fontSize: 18, height: 1.45),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onBook,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Book appointment'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.phone_in_talk),
              label: const Text('24/7 support'),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsBand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B3D18),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: const Center(
        child: Wrap(
          spacing: 42,
          runSpacing: 20,
          children: [
            _Stat('25+', 'Partner hospitals'),
            _Stat('120+', 'Verified doctors'),
            _Stat('10 min', 'Average booking time'),
            _Stat('24/7', 'Patient support'),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool compact;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          compact ? EdgeInsets.zero : const EdgeInsets.fromLTRB(24, 30, 24, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 15)),
          if (compact) const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class _ResponsiveCards extends StatelessWidget {
  final List<Widget> children;

  const _ResponsiveCards({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 680
                ? 2
                : 1;
        final width = (constraints.maxWidth - ((columns - 1) * 12)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _InfoCard(this.icon, this.title, this.text);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF1B5E20)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF1B5E20)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onTap, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF1B5E20)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w700)),
                Text(label),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;

  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      avatar: const Icon(Icons.tune, size: 16),
    );
  }
}

class _SuccessBanner extends StatelessWidget {
  final String text;

  const _SuccessBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2DF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF1B5E20)),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _Doctor {
  final String name;
  final String speciality;
  final String hospital;
  final String rating;
  final String nextSlot;

  const _Doctor({
    required this.name,
    required this.speciality,
    required this.hospital,
    required this.rating,
    required this.nextSlot,
  });
}

class _NavItem {
  final String label;
  final IconData icon;

  const _NavItem(this.label, this.icon);
}
