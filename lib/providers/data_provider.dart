// lib/providers/data_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/city_model.dart'; // <-- ADD THIS IMPORT
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../models/slot_data_model.dart';

class DataProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- THIS IS THE CORRECTED FUNCTION ---
  // It now returns a Future<List<CityModel>>
  Future<List<CityModel>> fetchCities() async {
    try {
      final snapshot = await _firestore.collection('cities').orderBy('name').get();
      if (snapshot.docs.isEmpty) return [];

      // Now it maps each document to a CityModel object
      return snapshot.docs.map((doc) => CityModel.fromFirestore(doc)).toList();

    } catch (e) {
      if (kDebugMode) print("Error fetching cities: $e");
      return [];
    }
  }

  // --- No changes needed for the methods below ---
  Future<List<HospitalModel>> fetchHospitalsByCity(String cityName) async {
    try {
      final snapshot = await _firestore
          .collection('hospitals')
          .where('city', isEqualTo: cityName)
          .get();
      return snapshot.docs.map((doc) => HospitalModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (kDebugMode) print("Error fetching hospitals for city $cityName: $e");
      return [];
    }
  }

  Future<List<DoctorModel>> fetchDoctorsForHospital(String hospitalId) async {
    try {
      final snapshot = await _firestore
          .collection('hospitals')
          .doc(hospitalId)
          .collection('doctors')
          .get();
      if (kDebugMode) {
        print("Found ${snapshot.docs.length} doctors for hospital ID: $hospitalId");
      }
      return snapshot.docs.map((doc) => DoctorModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (kDebugMode) print("Error fetching doctors for hospital $hospitalId: $e");
      return [];
    }
  }

  Future<SlotDataModel> fetchSlotData(String hospitalId, DateTime date) async {
    final dayToFetch = DateTime(date.year, date.month, date.day);
    final String docId = '${hospitalId}_${DateFormat('yyyy-MM-dd').format(dayToFetch)}';

    try {
      final scheduleDoc = await _firestore.collection('schedules').doc(docId).get();

      if (!scheduleDoc.exists) {
        return SlotDataModel(availableSlots: [], bookedSlots: []);
      }

      final scheduleData = scheduleDoc.data()!;
      final String startTimeStr = scheduleData['startTime'];
      final String endTimeStr = scheduleData['endTime'];
      final int duration = scheduleData['slotDuration'];
      final allPossibleSlots = _generateSlots(startTimeStr, endTimeStr, duration, dayToFetch);

      final startOfDay = dayToFetch;
      final endOfDay = DateTime(dayToFetch.year, dayToFetch.month, dayToFetch.day, 23, 59, 59);

      final appointmentsSnapshot = await _firestore
          .collection('appointments')
          .where('hospitalId', isEqualTo: hospitalId)
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('appointmentDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      final bookedSlots = appointmentsSnapshot.docs
          .map((doc) => doc.data()['timeSlot'] as String)
          .toSet();

      final availableSlots = allPossibleSlots.where((slot) => !bookedSlots.contains(slot)).toList();

      return SlotDataModel(availableSlots: availableSlots, bookedSlots: bookedSlots.toList());

    } catch (e) {
      if (kDebugMode) {
        print("Error fetching slot data: $e");
      }
      return SlotDataModel(availableSlots: [], bookedSlots: []);
    }
  }

  List<String> _generateSlots(String start, String end, int duration, DateTime date) {
    final List<String> slots = [];
    try {
      final startTime = TimeOfDay(hour: int.parse(start.split(':')[0]), minute: int.parse(start.split(':')[1]));
      final endTime = TimeOfDay(hour: int.parse(end.split(':')[0]), minute: int.parse(end.split(':')[1]));

      DateTime now = DateTime.now();
      DateTime currentSlotTime = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute);
      final endSlotTime = DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute);

      while (currentSlotTime.isBefore(endSlotTime)) {
        bool isPastSlotForToday = isSameDay(date, now) && currentSlotTime.isBefore(now);

        if (!isPastSlotForToday) {
          slots.add(DateFormat('hh:mm a').format(currentSlotTime));
        }
        currentSlotTime = currentSlotTime.add(Duration(minutes: duration));
      }
      return slots;
    } catch (e) {
      if (kDebugMode) print("Error generating slots: $e");
      return [];
    }
  }
}