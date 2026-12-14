import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_booking_app/services/demo_data_service.dart';

void main() {
  test('books an appointment and prevents the same slot twice', () {
    final data = DemoDataService();
    final doctor = data.doctors.first;
    final date = DateTime(2026, 12, 20);
    final appointment =
        data.book(doctor: doctor, date: date, time: doctor.slots.first);
    expect(data.appointments, contains(appointment));
    expect(
        () => data.book(doctor: doctor, date: date, time: doctor.slots.first),
        throwsStateError);
  });

  test('cancelling an appointment changes its status', () {
    final data = DemoDataService();
    final appointment = data.book(
        doctor: data.doctors.first,
        date: DateTime(2026, 12, 20),
        time: '09:30 AM');
    data.cancel(appointment);
    expect(appointment.status, 'Cancelled');
  });
}
