enum TriagePriority {
  high,
  medium,
  routine,
}

extension TriagePriorityExtension on TriagePriority {
  String get label {
    switch (this) {
      case TriagePriority.high:
        return 'High Priority';
      case TriagePriority.medium:
        return 'Medium Priority';
      case TriagePriority.routine:
        return 'Routine';
    }
  }

  String get shortLabel {
    switch (this) {
      case TriagePriority.high:
        return 'HIGH';
      case TriagePriority.medium:
        return 'MEDIUM';
      case TriagePriority.routine:
        return 'ROUTINE';
    }
  }

  String get urgencyGuidance {
    switch (this) {
      case TriagePriority.high:
        return 'Prompt Clinical Attention Needed.';
      case TriagePriority.medium:
        return 'Timely appointment recommended within 24-48 hours.';
      case TriagePriority.routine:
        return 'Routine clinical consultation scheduled.';
    }
  }
}

class TriageRecord {
  final String id;
  final String patientId;
  final String chiefComplaint;
  final List<String> extractedSymptoms;
  final String duration;
  final String severity; // High, Moderate, Mild
  final TriagePriority priority;
  final String matchedSpecialty; // e.g. Cardiology, Orthopedics, Gastroenterology
  final String specialtyRationale;
  final String structuredSummary;
  final String rawTranscript;
  final String routingReason;
  final DateTime createdAt;
  final bool specialistAvailableNow;

  TriageRecord({
    required this.id,
    required this.patientId,
    required this.chiefComplaint,
    required this.extractedSymptoms,
    required this.duration,
    required this.severity,
    required this.priority,
    required this.matchedSpecialty,
    required this.specialtyRationale,
    required this.structuredSummary,
    required this.rawTranscript,
    required this.routingReason,
    required this.createdAt,
    this.specialistAvailableNow = true,
  });

  TriageRecord copyWith({
    String? id,
    String? patientId,
    String? chiefComplaint,
    List<String>? extractedSymptoms,
    String? duration,
    String? severity,
    TriagePriority? priority,
    String? matchedSpecialty,
    String? specialtyRationale,
    String? structuredSummary,
    String? rawTranscript,
    String? routingReason,
    DateTime? createdAt,
    bool? specialistAvailableNow,
  }) {
    return TriageRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      extractedSymptoms: extractedSymptoms ?? this.extractedSymptoms,
      duration: duration ?? this.duration,
      severity: severity ?? this.severity,
      priority: priority ?? this.priority,
      matchedSpecialty: matchedSpecialty ?? this.matchedSpecialty,
      specialtyRationale: specialtyRationale ?? this.specialtyRationale,
      structuredSummary: structuredSummary ?? this.structuredSummary,
      rawTranscript: rawTranscript ?? this.rawTranscript,
      routingReason: routingReason ?? this.routingReason,
      createdAt: createdAt ?? this.createdAt,
      specialistAvailableNow: specialistAvailableNow ?? this.specialistAvailableNow,
    );
  }
}
