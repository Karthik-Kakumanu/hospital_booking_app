import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/admin_model.dart';
import '../models/appointment_model.dart';

class ApiService {
  final String _baseUrl = "http://10.0.2.2:8000/api";

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return json.decode(response.body);
    } else {
      throw HttpException('Server Error (${response.statusCode}): ${response.body}');
    }
  }

  Future<AdminModel> loginAdmin({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/admin/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({'email': email, 'password': password}),
      );
      final responseData = _handleResponse(response);
      return AdminModel.fromJson(responseData['data']);
    } catch (e) {
      print('Error in loginAdmin: $e');
      rethrow;
    }
  }

  Future<void> setTimeSlots({
    required String hospitalId,
    required String date,
    required String startTime,
    required String endTime,
    required int slotDuration,
  }) async {
    final url = Uri.parse('$_baseUrl/schedules');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({
          'hospital_id': hospitalId,
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
          'slot_duration': slotDuration,
        }),
      );
      _handleResponse(response);
    } catch (e) {
      print('Error in setTimeSlots: $e');
      rethrow;
    }
  }

  Future<List<AppointmentModel>> fetchAppointmentsForHospital(String hospitalId) async {
    final url = Uri.parse('$_baseUrl/hospitals/$hospitalId/appointments');
    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );
      final responseData = _handleResponse(response);
      final List<dynamic> appointmentsJson = responseData['data'];
      return appointmentsJson.map((json) => AppointmentModel.fromJson(json)).toList();
    } catch (e) {
      print('Error in fetchAppointmentsForHospital: $e');
      rethrow;
    }
  }
}