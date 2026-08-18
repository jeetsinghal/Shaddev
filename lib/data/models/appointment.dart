import 'triage_record.dart';

class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorName;
  final String specialty;
  final TriagePriority priority;
  final DateTime scheduledDateTime;
  final String formattedTime; // e.g. "Tomorrow, 10:00 AM"
  final String consultationType; // "In-Person", "Telehealth", "Fast-track Review"
  final String status; // "Scheduled", "Completed", "In-Progress", "Cancelled"

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorName,
    required this.specialty,
    required this.priority,
    required this.scheduledDateTime,
    required this.formattedTime,
    this.consultationType = "In-Person",
    this.status = "Scheduled",
  });

  Appointment copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? doctorName,
    String? specialty,
    TriagePriority? priority,
    DateTime? scheduledDateTime,
    String? formattedTime,
    String? consultationType,
    String? status,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      priority: priority ?? this.priority,
      scheduledDateTime: scheduledDateTime ?? this.scheduledDateTime,
      formattedTime: formattedTime ?? this.formattedTime,
      consultationType: consultationType ?? this.consultationType,
      status: status ?? this.status,
    );
  }
}
