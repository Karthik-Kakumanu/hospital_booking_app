import 'package:flutter/material.dart';

import 'admin/hospital_schedule_management_screen.dart';
import 'admin/video_create_e_prescription_screen.dart';
import 'pdf_viewer_screen.dart';
import 'video_e_prescriptions_list_screen.dart';

class DevLauncherScreen extends StatelessWidget {
  const DevLauncherScreen({super.key});

  static const _sampleAppointment = {
    'appointmentId': 'dev-appointment-001',
    'patientId': 'dev-patient-001',
    'patientName': 'Demo Patient',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFA5D6A7),
        title: Row(
          children: [
            Image.asset('assets/images/icon.png', width: 28, height: 28),
            const SizedBox(width: 8),
            const Text('MediKonn', style: TextStyle(color: Color(0xFF1B5E20))),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Development Pages',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _LauncherTile(
            icon: Icons.description,
            title: 'Video E-Prescriptions',
            subtitle: 'View saved e-prescriptions from Firestore.',
            onTap: () => _open(context, const VideoEPrescriptionsListScreen()),
          ),
          _LauncherTile(
            icon: Icons.note_add,
            title: 'Create E-Prescription',
            subtitle:
                'Open the prescription form with sample appointment data.',
            onTap: () => _open(
              context,
              const VideoCreateEPrescriptionScreen(
                appointmentId: 'dev-appointment-001',
                appointmentData: _sampleAppointment,
              ),
            ),
          ),
          _LauncherTile(
            icon: Icons.calendar_month,
            title: 'Hospital Schedule Management',
            subtitle: 'Generate interval or specific slots for sample IDs.',
            onTap: () => _open(
              context,
              const HospitalScheduleManagementScreen(
                hospitalId: 'dev-hospital-001',
                doctorId: 'dev-doctor-001',
              ),
            ),
          ),
          _LauncherTile(
            icon: Icons.picture_as_pdf,
            title: 'PDF Viewer',
            subtitle: 'Open the platform-specific PDF viewer screen.',
            onTap: () => _open(
              context,
              const PdfViewerScreen(
                url: 'https://example.com/sample.pdf',
                title: 'Sample E-Prescription.pdf',
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _LauncherTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LauncherTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF1B5E20)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
