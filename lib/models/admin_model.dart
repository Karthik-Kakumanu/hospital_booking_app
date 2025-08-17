// File: lib/models/admin_model.dart

import 'hospital_model.dart';

class AdminModel {
  final String id;
  final String username;

  final HospitalModel hospital;

  AdminModel({
    required this.id,
    required this.username,
    required this.hospital,
  });

  // Factory constructor to create an AdminModel from JSON.
  // This is used by your ApiService.
  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'].toString(), // Convert ID to String for consistency
      username: json['username'],
      hospital: HospitalModel.fromJson(json['hospital']),
    );
  }
}