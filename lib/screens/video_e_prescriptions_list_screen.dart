import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/slot_data_model.dart';
import '../services/download_service.dart';
import 'pdf_viewer_screen.dart';

class VideoEPrescriptionsListScreen extends StatelessWidget {
  const VideoEPrescriptionsListScreen({super.key});

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final d = ts.toDate();
    return DateFormat('yyyy-MM-dd').format(d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFA5D6A7),
        title: Row(
          children: [
            Image.asset('assets/images/icon.png', width: 28, height: 28),
            const SizedBox(width: 8),
            const Text(
              'MediKonn',
              style: TextStyle(color: Color(0xFF1B5E20)),
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('video_e-prescriptions')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load prescriptions.\n\n${snap.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No prescriptions found.'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final d = docs[index];
              final data = d.data() as Map<String, dynamic>;
              final patientName = SlotDataModel.sanitizeDisplayName(
                data['patientName']?.toString(),
              );
              final createdAt = data['createdAt'] as Timestamp?;
              return ListTile(
                title: Text(patientName),
                subtitle: Text(_formatDate(createdAt)),
                onTap: () => _openOptions(context, data),
              );
            },
          );
        },
      ),
    );
  }

  void _openOptions(BuildContext context, Map<String, dynamic> data) {
    final patientName = SlotDataModel.sanitizeDisplayName(
      data['patientName']?.toString(),
    );
    final createdAt = data['createdAt'] is Timestamp
        ? (data['createdAt'] as Timestamp).toDate()
        : DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd').format(createdAt);
    final safePatientName = patientName.replaceAll(RegExp(r'\s+'), '_');
    final fileName = '${safePatientName}_EPrescription_$dateStr.pdf';
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              if (kIsWeb)
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('Download PDF'),
                  onTap: () async {
                    await downloadFile(data['pdfUrl'], fileName);
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                ),
              if (!kIsWeb)
                ListTile(
                  leading: const Icon(Icons.visibility),
                  title: const Text('View'),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PdfViewerScreen(
                          url: data['pdfUrl'],
                          title: fileName,
                        ),
                      ),
                    );
                  },
                ),
              if (!kIsWeb)
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('Download'),
                  onTap: () async {
                    await downloadFile(data['pdfUrl'], fileName);
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
