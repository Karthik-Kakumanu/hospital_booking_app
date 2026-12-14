import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationModel {
  final String name;
  final String dosage;
  final String duration;

  MedicationModel({
    required this.name,
    required this.dosage,
    required this.duration,
  });

  factory MedicationModel.fromMap(Map<String, dynamic> m) => MedicationModel(
        name: m['name'] ?? '',
        dosage: m['dosage'] ?? '',
        duration: m['duration'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'dosage': dosage,
        'duration': duration,
      };
}

class VideoEPrescriptionModel {
  final String appointmentId;
  final String patientId;
  final String patientName;
  final String diagnosis;
  final String advice;
  final List<MedicationModel> medications;
  final String? pdfUrl;
  final Timestamp? createdAt;
  final String? userId;

  VideoEPrescriptionModel({
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.diagnosis,
    required this.advice,
    required this.medications,
    this.pdfUrl,
    this.createdAt,
    this.userId,
  });

  factory VideoEPrescriptionModel.fromAppointment(Map<String, dynamic> appt) {
    final meds = <MedicationModel>[];
    if (appt['medications'] is List) {
      for (final m in appt['medications']) {
        if (m is Map<String, dynamic>) meds.add(MedicationModel.fromMap(m));
      }
    }

    return VideoEPrescriptionModel(
      appointmentId: appt['appointmentId'] ?? appt['id'] ?? '',
      patientId: appt['patientId'] ?? '',
      patientName: appt['patientName'] ?? '',
      diagnosis: appt['diagnosis'] ?? '',
      advice: appt['advice'] ?? '',
      medications: meds,
      pdfUrl: appt['pdfUrl'],
      createdAt: appt['createdAt'] is Timestamp ? appt['createdAt'] : null,
      userId: appt['userId'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'appointmentId': appointmentId,
        'patientId': patientId,
        'patientName': patientName,
        'diagnosis': diagnosis,
        'advice': advice,
        'medications': medications.map((m) => m.toMap()).toList(),
        'pdfUrl': pdfUrl,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
        'userId': userId,
      };
}
