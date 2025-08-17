// lib/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String phone;
  final String? name;
  final String? address;
  final String? city;
  final DateTime? dob;
  final int? weight;
  final String? gender;
  String? photoUrl; // <-- MODIFIED: Removed 'final' to make it updatable

  UserModel({
    required this.id,
    required this.phone,
    this.name,
    this.address,
    this.city,
    this.dob,
    this.weight,
    this.gender,
    this.photoUrl,
  });

  // Helper function to parse date data safely
  static DateTime? _parseDob(dynamic dobData) {
    if (dobData is Timestamp) return dobData.toDate();
    if (dobData is String) return DateTime.tryParse(dobData);
    if (dobData is DateTime) return dobData;
    return null;
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel(
      id: doc.id,
      phone: data['phone'] ?? '',
      name: data['name'] as String?,
      address: data['address'] as String?,
      city: data['city'] as String?,
      dob: _parseDob(data['dob']),
      weight: (data['weight'] as num?)?.toInt(), // Safely convert num to int
      gender: data['gender'] as String?,
      photoUrl: data['photoUrl'] as String?,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      phone: json['phone'] as String? ?? '',
      name: json['name'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      dob: _parseDob(json['dob']),
      weight: (json['weight'] as num?)?.toInt(), // Safely convert num to int
      gender: json['gender'] as String?,
      photoUrl: json['photoUrl'] as String?,
    );
  }
}