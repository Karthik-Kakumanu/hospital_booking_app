// lib/models/hospital_model.dart (DEFINITIVE TRANSITIONAL VERSION)

import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalModel {
  final String id;
  final String name;
  final String address;
  final String? city;
  final String? imageUrl;
  final int doctorCount;
  final List<String> specialties;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    this.city,
    this.imageUrl,
    this.doctorCount = 0,
    this.specialties = const [],
  });

  bool get isMultiSpecialty => doctorCount > 0;

  // Factory for the new Firestore structure
  factory HospitalModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return HospitalModel(
      id: doc.id,
      name: data['name'] ?? 'Unnamed Hospital',
      address: data['address'] ?? 'Address not available',
      city: data['city'],
      imageUrl: data['imageUrl'],
      doctorCount: data['doctorCount'] ?? 0,
      specialties: List<String>.from(data['specialties'] ?? []),
    );
  }

  // <<< THIS IS THE FIX for your admin_model and api_service errors >>>
  // Factory for the old JSON structure to ensure backward compatibility
  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    return HospitalModel(
      id: json['id'].toString(), // Safely handle if ID was int or string
      name: json['name'] ?? 'Unnamed Hospital',
      address: json['address'] ?? 'Address not available',
      city: json['city'],
      imageUrl: json['imageUrl'],
      // If the old JSON had a 'doctors' list, get the count. Otherwise, default to 0.
      doctorCount: (json['doctors'] as List?)?.length ?? 0,
      // If the old JSON doesn't have our new 'specialties' field, default to an empty list.
      specialties: List<String>.from(json['specialties'] ?? []),
    );
  }
}