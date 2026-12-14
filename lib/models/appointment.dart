class Appointment {
  final String id;
  final String doctorId;
  final String doctorName;
  final String speciality;
  final String hospital;
  final DateTime date;
  final String time;
  String status;

  Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.speciality,
    required this.hospital,
    required this.date,
    required this.time,
    this.status = 'Upcoming',
  });
}
