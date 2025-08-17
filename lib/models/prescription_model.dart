// lib/models/prescription_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String name;
  final String dosage; // e.g., "1-0-1"
  final String duration; // e.g., "5 days"

  Medicine({required this.name, required this.dosage, required this.duration});

  // For saving to Firestore
  Map<String, dynamic> toMap() => {'name': name, 'dosage': dosage, 'duration': duration};

  // For reading from Firestore
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      duration: map['duration'] ?? '',
    );
  }
}

class PrescriptionModel {
  final String id; // Firestore document ID
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final String hospitalId;
  final Timestamp createdAt;
  final List<Medicine> medicines;
  final List<String> labTests;
  final String notes;

  PrescriptionModel({
    this.id = '',
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.hospitalId,
    required this.createdAt,
    this.medicines = const [],
    this.labTests = const [],
    this.notes = '',
  });

  // For SAVING to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'hospitalId': hospitalId,
      'createdAt': createdAt,
      'medicines': medicines.map((m) => m.toMap()).toList(), // Convert list of objects to list of maps
      'labTests': labTests,
      'notes': notes,
    };
  }

  // For READING from Firestore
  factory PrescriptionModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return PrescriptionModel(
      id: doc.id,
      appointmentId: data['appointmentId'] ?? '',
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      hospitalId: data['hospitalId'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      medicines: (data['medicines'] as List<dynamic>?)
          ?.map((m) => Medicine.fromMap(m as Map<String, dynamic>))
          .toList() ?? [],
      labTests: List<String>.from(data['labTests'] ?? []),
      notes: data['notes'] ?? '',
    );
  }
}