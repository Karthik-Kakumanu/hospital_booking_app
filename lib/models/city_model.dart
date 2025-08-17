// lib/models/city_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class CityModel {
  final String name;
  final String imageUrl;

  CityModel({
    required this.name,
    required this.imageUrl,
  });

  factory CityModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CityModel(
      name: data['name'] ?? 'Unknown City',
      imageUrl: data['imageUrl'] ?? '', // Default to empty string if no URL
    );
  }
}