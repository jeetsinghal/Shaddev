import 'triage_record.dart';

class Patient {
  final String id;
  final String name;
  final String initials;
  final int age;
  final String gender;
  final String contact;
  final String chiefComplaint;
  final TriagePriority priority;
  final String waitingTime;
  final String locationOrRoom;
  final String medicalHistory;
  final List<String> currentMedications;
  final int adherenceRate; // percentage 0-100
  final TriageRecord? activeTriage;
  final String? doctorNotes;
  final String status; // 'waiting', 'in-consultation', 'reviewed', 'discharged'

  Patient({
    required this.id,
    required this.name,
    required this.initials,
    required this.age,
    required this.gender,
    required this.contact,
    required this.chiefComplaint,
    required this.priority,
    required this.waitingTime,
    required this.locationOrRoom,
    required this.medicalHistory,
    required this.currentMedications,
    required this.adherenceRate,
    this.activeTriage,
    this.doctorNotes,
    this.status = 'waiting',
  });

  Patient copyWith({
    String? id,
    String? name,
    String? initials,
    int? age,
    String? gender,
    String? contact,
    String? chiefComplaint,
    TriagePriority? priority,
    String? waitingTime,
    String? locationOrRoom,
    String? medicalHistory,
    List<String>? currentMedications,
    int? adherenceRate,
    TriageRecord? activeTriage,
    String? doctorNotes,
    String? status,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      contact: contact ?? this.contact,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      priority: priority ?? this.priority,
      waitingTime: waitingTime ?? this.waitingTime,
      locationOrRoom: locationOrRoom ?? this.locationOrRoom,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      currentMedications: currentMedications ?? this.currentMedications,
      adherenceRate: adherenceRate ?? this.adherenceRate,
      activeTriage: activeTriage ?? this.activeTriage,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      status: status ?? this.status,
    );
  }
}
