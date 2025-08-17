import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/admin_model.dart';
import '../models/appointment_model.dart';
import '../models/hospital_model.dart';

class AdminProvider with ChangeNotifier {
  AdminModel? _currentAdmin;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AdminModel? get currentAdmin => _currentAdmin;
  bool get isAdminLoggedIn => _currentAdmin != null;

  Future<void> login(String username, String password) async {
    try {
      final querySnapshot = await _firestore
          .collection('admins')
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('Invalid username or password.');
      }

      final adminDoc = querySnapshot.docs.first;
      final data = adminDoc.data();
      final hospitalId = data['hospitalId'] as String?;

      if (hospitalId == null || hospitalId.isEmpty) {
        throw Exception('Admin account is not linked to a hospital.');
      }

      // <<< CRITICAL FIX: Fetch the FULL hospital document >>>
      // Instead of creating a partial HospitalModel, we fetch the real one.
      // This ensures the ID and all other data is 100% correct.
      final hospitalDoc = await _firestore.collection('hospitals').doc(hospitalId).get();
      if (!hospitalDoc.exists) {
        throw Exception('The linked hospital (ID: $hospitalId) does not exist.');
      }

      final fullHospitalModel = HospitalModel.fromFirestore(hospitalDoc);

      _currentAdmin = AdminModel(
        id: adminDoc.id,
        username: data['username'],
        hospital: fullHospitalModel, // Use the complete, correct hospital model
      );

      notifyListeners();

    } catch (e) {
      _currentAdmin = null;
      rethrow;
    }
  }

  void logout() {
    _currentAdmin = null;
    notifyListeners();
  }

  Future<List<AppointmentModel>> fetchAppointmentsForHospital() async {
    if (_currentAdmin == null) return [];

    try {
      // Use the now-guaranteed-correct hospital ID
      final querySnapshot = await _firestore
          .collection('appointments')
          .where('hospitalId', isEqualTo: _currentAdmin!.hospital.id)
          .orderBy('appointmentDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      if (kDebugMode) print("Error fetching admin appointments: $e");
      return [];
    }
  }
}