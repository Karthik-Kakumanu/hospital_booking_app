import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String? qualifications; // The field is definitely here
  final String? imageUrl;
  final int? fee;
  final List<String> hospitalIds;

  DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    this.qualifications, // It's in the constructor
    this.imageUrl,
    this.fee,
    required this.hospitalIds,
  });

  factory DoctorModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return DoctorModel(
      id: doc.id,
      name: data['name'] ?? '',
      specialty: data['specialty'] ?? '',
      qualifications: data['qualifications'], // And it's being read from Firestore
      imageUrl: data['imageUrl'],
      fee: data['fee'] as int?,
      hospitalIds: List<String>.from(data['hospitalIds'] ?? []),
    );
  }
}