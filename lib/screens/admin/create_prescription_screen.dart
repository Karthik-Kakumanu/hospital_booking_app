// lib/screens/admin/create_prescription_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/appointment_model.dart';
import '../../models/prescription_model.dart';
import '../../providers/prescription_provider.dart';

// Helper class to manage controllers for each medicine row
class MedicineController {
  final TextEditingController nameController;
  final TextEditingController dosageController;
  final TextEditingController durationController;

  MedicineController()
      : nameController = TextEditingController(),
        dosageController = TextEditingController(),
        durationController = TextEditingController();

  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    durationController.dispose();
  }
}

class CreatePrescriptionScreen extends StatefulWidget {
  final AppointmentModel appointment;

  const CreatePrescriptionScreen({super.key, required this.appointment});

  @override
  State<CreatePrescriptionScreen> createState() => _CreatePrescriptionScreenState();
}

class _CreatePrescriptionScreenState extends State<CreatePrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<MedicineController> _medicineControllers = [];
  final List<TextEditingController> _labTestControllers = [];
  final _notesController = TextEditingController();

  bool _isLoading = false;
  final Color _primaryColor = const Color(0xFF1B5E20);

  @override
  void initState() {
    super.initState();
    // Start with one empty row for medicine and lab test for convenience
    _addMedicineRow();
    _addLabTestRow();
  }

  @override
  void dispose() {
    for (var controller in _medicineControllers) {
      controller.dispose();
    }
    for (var controller in _labTestControllers) {
      controller.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  void _addMedicineRow() {
    setState(() {
      _medicineControllers.add(MedicineController());
    });
  }

  void _removeMedicineRow(int index) {
    setState(() {
      _medicineControllers[index].dispose();
      _medicineControllers.removeAt(index);
    });
  }

  void _addLabTestRow() {
    setState(() {
      _labTestControllers.add(TextEditingController());
    });
  }

  void _removeLabTestRow(int index) {
    setState(() {
      _labTestControllers[index].dispose();
      _labTestControllers.removeAt(index);
    });
  }

  Future<void> _savePrescription() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar('Please fill all required fields.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final List<Medicine> medicines = _medicineControllers
        .where((c) => c.nameController.text.isNotEmpty) // Only include non-empty rows
        .map((c) => Medicine(
      name: c.nameController.text,
      dosage: c.dosageController.text,
      duration: c.durationController.text,
    ))
        .toList();

    final List<String> labTests = _labTestControllers
        .where((c) => c.text.isNotEmpty) // Only include non-empty rows
        .map((c) => c.text)
        .toList();

    final newPrescription = PrescriptionModel(
      appointmentId: widget.appointment.id,
      patientId: widget.appointment.userId,
      doctorId: widget.appointment.doctorId,
      hospitalId: widget.appointment.hospitalId,
      createdAt: Timestamp.now(),
      medicines: medicines,
      labTests: labTests,
      notes: _notesController.text,
    );

    try {
      final prescriptionProvider = Provider.of<PrescriptionProvider>(context, listen: false);
      await prescriptionProvider.createPrescription(newPrescription);
      _showSnackBar('Prescription saved successfully!', isError: false);
      if(mounted) Navigator.of(context).pop(); // Go back after success
    } catch (e) {
      _showSnackBar('Failed to save prescription: $e', isError: true);
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Issue Prescription', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: _primaryColor)),
        iconTheme: IconThemeData(color: _primaryColor),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader('Medicines'),
            ..._buildMedicineList(),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add Medicine'),
                onPressed: _addMedicineRow,
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('Recommended Lab Tests'),
            ..._buildLabTestList(),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add Lab Test'),
                onPressed: _addLabTestRow,
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('General Notes'),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                hintText: 'e.g., Follow up after 5 days, drink plenty of water.',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _savePrescription,
          icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.save_rounded),
          label: _isLoading
              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white))
              : const Text('Save Prescription'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            textStyle: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMedicineList() {
    return List.generate(_medicineControllers.length, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _medicineControllers[index].nameController,
                decoration: const InputDecoration(labelText: 'Medicine Name'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _medicineControllers[index].dosageController,
                decoration: const InputDecoration(labelText: 'Dosage', hintText: '1-0-1'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _medicineControllers[index].durationController,
                decoration: const InputDecoration(labelText: 'Duration', hintText: '5 days'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
              onPressed: () => _removeMedicineRow(index),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _buildLabTestList() {
    return List.generate(_labTestControllers.length, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _labTestControllers[index],
                decoration: const InputDecoration(labelText: 'Test Name', hintText: 'e.g., Complete Blood Count'),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
              onPressed: () => _removeLabTestRow(index),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: _primaryColor.withOpacity(0.8)),
      ),
    );
  }
}