import 'package:flutter_test/flutter_test.dart';
import 'package:shaddev/data/models/triage_record.dart';
import 'package:shaddev/data/services/voice_triage_service.dart';
import 'package:shaddev/providers/app_state_provider.dart';

void main() {
  group('VoiceTriageService Tests', () {
    test('Identifies acute cardiopulmonary chest pain as HIGH Priority & Cardiology', () {
      const transcript =
          'Mujhe kal se chest mein pain hai aur saans lene mein bhi dikkat ho rahi hai.';
      final result = VoiceTriageService.processVoiceInput(
        rawTranscript: transcript,
        patientId: 'P-101',
      );

      expect(result.record.priority, equals(TriagePriority.high));
      expect(result.record.matchedSpecialty, equals('Cardiology'));
      expect(result.isPotentiallyEmergency, isTrue);
      expect(result.record.extractedSymptoms, contains('Chest discomfort / pain'));
    });

    test('Identifies abdominal pain as Gastroenterology', () {
      const transcript =
          'Mere pet ke right side mein kal raat se bahut tez dard ho raha hai aur ultee bhi aa rahi hai.';
      final result = VoiceTriageService.processVoiceInput(
        rawTranscript: transcript,
        patientId: 'P-104',
      );

      expect(result.record.priority, equals(TriagePriority.medium));
      expect(result.record.matchedSpecialty, equals('Gastroenterology'));
      expect(result.record.extractedSymptoms,
          contains('Right-quadrant abdominal discomfort'));
    });

    test('Identifies joint pain as Orthopedics', () {
      const transcript =
          'I have severe pain and swelling in my knee joint for 4 days.';
      final result = VoiceTriageService.processVoiceInput(
        rawTranscript: transcript,
        patientId: 'P-105',
      );

      expect(result.record.priority, equals(TriagePriority.medium));
      expect(result.record.matchedSpecialty, equals('Orthopedics'));
    });

    test('Identifies routine refill as General Medicine ROUTINE', () {
      const transcript =
          'I need a routine refill prescription for my diabetes medicine.';
      final result = VoiceTriageService.processVoiceInput(
        rawTranscript: transcript,
        patientId: 'P-103',
      );

      expect(result.record.priority, equals(TriagePriority.routine));
      expect(result.record.matchedSpecialty, equals('General Medicine'));
    });
  });

  group('AppStateProvider Tests', () {
    test('Mark medication taken updates stock and adherence rate', () {
      final provider = AppStateProvider();
      final initialAdherence = provider.adherenceRate;
      final med = provider.medications.first;
      final initialStock = med.stockRemaining;

      provider.markMedicationTaken(med.id);

      final updatedMed =
          provider.medications.firstWhere((m) => m.id == med.id);
      expect(updatedMed.isDueNow, isFalse);
      expect(updatedMed.isTakenToday, isTrue);
      expect(updatedMed.stockRemaining, equals(initialStock - 1));
      expect(provider.adherenceRate, greaterThanOrEqualTo(initialAdherence));
    });

    test('Refill medication increases stock count', () {
      final provider = AppStateProvider();
      final med = provider.medications.firstWhere((m) => m.isLowStock);
      final initialStock = med.stockRemaining;

      provider.refillMedication(med.id, count: 30);

      final updatedMed =
          provider.medications.firstWhere((m) => m.id == med.id);
      expect(updatedMed.stockRemaining, equals(initialStock + 30));
    });

    test('Doctor priority override modifies patient status in real time', () {
      final provider = AppStateProvider();
      const patientId = 'P-102'; // Elena K. (Medium)

      provider.updatePatientPriority(patientId, TriagePriority.high,
          note: 'Escalated due to wheezing');

      final patient =
          provider.patientsQueue.firstWhere((p) => p.id == patientId);
      expect(patient.priority, equals(TriagePriority.high));
      expect(patient.doctorNotes, equals('Escalated due to wheezing'));
    });
  });
}
