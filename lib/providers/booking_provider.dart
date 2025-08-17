import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment_model.dart';

class BookingProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> createAppointment(AppointmentModel appointment) async {
    _isLoading = true;
    notifyListeners();
    try {
      // The toFirestore() method from our new model makes this clean
      await _firestore.collection('appointments').add(appointment.toFirestore());
    } catch (e) {
      if (kDebugMode) print("Error creating appointment: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}