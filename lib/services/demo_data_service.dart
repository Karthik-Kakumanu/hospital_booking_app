import '../models/appointment.dart';

class Doctor {
  final String id;
  final String name;
  final String speciality;
  final String hospital;
  final String location;
  final double rating;
  final String experience;
  final List<String> slots;

  const Doctor(
      {required this.id,
      required this.name,
      required this.speciality,
      required this.hospital,
      required this.location,
      required this.rating,
      required this.experience,
      required this.slots});
}

class DemoDataService {
  final List<Doctor> doctors = const [
    Doctor(
        id: 'rao',
        name: 'Dr. Ananya Rao',
        speciality: 'Cardiology',
        hospital: 'MediKonn City Hospital',
        location: 'Banjara Hills',
        rating: 4.9,
        experience: '12 years experience',
        slots: ['09:30 AM', '11:00 AM', '04:30 PM']),
    Doctor(
        id: 'menon',
        name: 'Dr. Vivek Menon',
        speciality: 'General Medicine',
        hospital: 'Greenlife Medical Centre',
        location: 'Jubilee Hills',
        rating: 4.8,
        experience: '9 years experience',
        slots: ['10:00 AM', '01:30 PM', '05:00 PM']),
    Doctor(
        id: 'shah',
        name: 'Dr. Priya Shah',
        speciality: 'Dermatology',
        hospital: 'MediKonn Skin Clinic',
        location: 'Gachibowli',
        rating: 4.7,
        experience: '8 years experience',
        slots: ['09:00 AM', '02:15 PM', '06:00 PM']),
    Doctor(
        id: 'nair',
        name: 'Dr. Arjun Nair',
        speciality: 'Orthopaedics',
        hospital: 'CarePlus Hospital',
        location: 'Kondapur',
        rating: 4.8,
        experience: '14 years experience',
        slots: ['10:30 AM', '12:00 PM', '03:30 PM']),
  ];

  final List<Appointment> _appointments = [];
  List<Appointment> get appointments => List.unmodifiable(_appointments);

  Appointment book(
      {required Doctor doctor, required DateTime date, required String time}) {
    final duplicate = _appointments.any((a) =>
        a.doctorId == doctor.id &&
        _sameDay(a.date, date) &&
        a.time == time &&
        a.status == 'Upcoming');
    if (duplicate) {
      throw StateError(
          'This time slot is already booked. Please choose another slot.');
    }
    final appointment = Appointment(
        id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
        doctorId: doctor.id,
        doctorName: doctor.name,
        speciality: doctor.speciality,
        hospital: doctor.hospital,
        date: date,
        time: time);
    _appointments.add(appointment);
    return appointment;
  }

  void cancel(Appointment appointment) => appointment.status = 'Cancelled';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
