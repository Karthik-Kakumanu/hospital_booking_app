// lib/models/appointment_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final int patientAge;
  final String patientGender;
  final String doctorId;
  final String doctorName;
  final String hospitalId;
  final String hospitalName;
  final String specialty;
  final DateTime appointmentDate;
  final String timeSlot;
  final Timestamp createdAt;
  final double fee;

  AppointmentModel({
    this.id = '',
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.patientAge,
    required this.patientGender,
    required this.doctorId,
    required this.doctorName,
    required this.hospitalId,
    required this.hospitalName,
    required this.specialty,
    required this.appointmentDate,
    required this.timeSlot,
    required this.createdAt,
    required this.fee,
  });

  // --- FIX 1: RENAMED from toJson to toFirestore ---
  // This fixes the error in booking_provider.dart
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'patientAge': patientAge,
      'patientGender': patientGender,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'specialty': specialty,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'timeSlot': timeSlot,
      'createdAt': createdAt,
      'fee': fee,
    };
  }

  // --- FIX 2: RENAMED from fromSnapshot to fromFirestore ---
  // This fixes the error in admin_provider.dart
  factory AppointmentModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AppointmentModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      patientAge: data['patientAge'] ?? 0,
      patientGender: data['patientGender'] ?? 'N/A',
      doctorId: data['doctorId'] ?? '',
      doctorName: data['doctorName'] ?? '',
      hospitalId: data['hospitalId'] ?? '',
      hospitalName: data['hospitalName'] ?? '',
      specialty: data['specialty'] ?? '',
      appointmentDate: (data['appointmentDate'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      fee: (data['fee'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // --- FIX 3: ADDED the missing fromJson factory ---
  // This fixes the error in api_service.dart
  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] ?? json['_id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userPhone: json['userPhone'] ?? '',
      patientAge: json['patientAge'] ?? 0,
      patientGender: json['patientGender'] ?? 'N/A',
      doctorId: json['doctorId'] ?? '',
      doctorName: json['doctorName'] ?? '',
      hospitalId: json['hospitalId'] ?? '',
      hospitalName: json['hospitalName'] ?? '',
      specialty: json['specialty'] ?? '',
      // Handle both Timestamp and String date formats
      appointmentDate: json['appointmentDate'] is Timestamp
          ? (json['appointmentDate'] as Timestamp).toDate()
          : DateTime.tryParse(json['appointmentDate']?.toString() ?? '') ?? DateTime.now(),
      timeSlot: json['timeSlot'] ?? '',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp)
          : Timestamp.now(),
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
    );
  }
}