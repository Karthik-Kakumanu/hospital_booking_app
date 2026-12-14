import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/video_e_prescription_model.dart';
import '../../services/pdf_generator_service.dart';

class VideoCreateEPrescriptionScreen extends StatefulWidget {
  final String appointmentId;
  final Map<String, dynamic>? appointmentData;

  const VideoCreateEPrescriptionScreen({
    super.key,
    required this.appointmentId,
    this.appointmentData,
  });

  @override
  State<VideoCreateEPrescriptionScreen> createState() =>
      _VideoCreateEPrescriptionScreenState();
}

class _VideoCreateEPrescriptionScreenState
    extends State<VideoCreateEPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  final _adviceController = TextEditingController();
  final List<Map<String, TextEditingController>> _medRows = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _addMedRow();
  }

  void _addMedRow() {
    setState(() {
      _medRows.add({
        'name': TextEditingController(),
        'dosage': TextEditingController(),
        'duration': TextEditingController(),
      });
    });
  }

  void _removeMedRow(int index) {
    setState(() {
      final row = _medRows.removeAt(index);
      for (final controller in row.values) {
        controller.dispose();
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final meds = _medRows
        .map(
          (r) => MedicationModel(
            name: r['name']!.text.trim(),
            dosage: r['dosage']!.text.trim(),
            duration: r['duration']!.text.trim(),
          ),
        )
        .where((m) => m.name.isNotEmpty)
        .toList();

    final model = VideoEPrescriptionModel(
      appointmentId: widget.appointmentId,
      patientId: widget.appointmentData?['patientId'] ?? '',
      patientName: widget.appointmentData?['patientName'] ?? 'Unknown',
      diagnosis: _diagnosisController.text,
      advice: _adviceController.text,
      medications: meds,
      userId: FirebaseAuth.instance.currentUser?.uid,
    );

    final bytes = await generateEPrescriptionPdf(model);

    final ref = FirebaseStorage.instance
        .ref()
        .child('video_e-prescriptions/${widget.appointmentId}.pdf');
    await ref.putData(bytes, SettableMetadata(contentType: 'application/pdf'));
    final url = await ref.getDownloadURL();

    final firestoreDoc = FirebaseFirestore.instance
        .collection('video_e-prescriptions')
        .doc(widget.appointmentId);
    final docMap = model.toFirestore();
    docMap['pdfUrl'] = url;
    docMap['createdAt'] = FieldValue.serverTimestamp();
    await firestoreDoc.set(docMap);

    setState(() => _saving = false);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    _adviceController.dispose();
    for (final row in _medRows) {
      for (final controller in row.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create E-Prescription')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: _diagnosisController,
              decoration: const InputDecoration(labelText: 'Diagnosis'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _adviceController,
              decoration: const InputDecoration(labelText: 'Advice'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            const Text('Medications',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _medRows.length,
                itemBuilder: (context, index) {
                  final row = _medRows[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(children: [
                        Expanded(
                          child: TextFormField(
                            controller: row['name'],
                            decoration:
                                const InputDecoration(labelText: 'Name'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: row['dosage'],
                            decoration:
                                const InputDecoration(labelText: 'Dosage'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: row['duration'],
                            decoration:
                                const InputDecoration(labelText: 'Duration'),
                          ),
                        ),
                        IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _removeMedRow(index))
                      ]),
                    ),
                  );
                },
              ),
            ),
            Row(children: [
              ElevatedButton(
                  onPressed: _addMedRow, child: const Text('Add Medication')),
              const Spacer(),
              ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const CircularProgressIndicator()
                      : const Text('Save'))
            ])
          ]),
        ),
      ),
    );
  }
}
