// lib/providers/prescription_provider.dart
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prescription_model.dart';

class PrescriptionProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> createPrescription(PrescriptionModel prescription) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestore.collection('prescriptions').add(prescription.toFirestore());
    } catch (e) {
      if (kDebugMode) {
        print("Error creating prescription: $e");
      }
      rethrow; // Let the UI handle the error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}