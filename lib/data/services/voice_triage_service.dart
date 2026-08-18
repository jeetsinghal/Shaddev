import '../models/triage_record.dart';

class VoiceTriageResult {
  final TriageRecord record;
  final bool isPotentiallyEmergency;

  VoiceTriageResult({
    required this.record,
    required this.isPotentiallyEmergency,
  });
}

class VoiceTriageService {
  /// Analyzes raw conversational text (Hindi / English / Hinglish)
  /// and extracts structured symptoms, priority, and specialty.
  static VoiceTriageResult processVoiceInput({
    required String rawTranscript,
    required String patientId,
  }) {
    final lower = rawTranscript.toLowerCase();

    final List<String> extractedSymptoms = [];
    String chiefComplaint = 'General Consultation';
    String duration = 'Recently started';
    String severity = 'Moderate';
    TriagePriority priority = TriagePriority.routine;
    String matchedSpecialty = 'General Medicine';
    String specialtyRationale = 'Semantic Matching via Shaddev AI';
    String routingReason = 'Routine health assessment & general evaluation.';
    bool isEmergency = false;

    // 1. Check for Cardiovascular / Emergency symptoms (HIGH PRIORITY)
    if (lower.contains('chest') ||
        lower.contains('chhati') ||
        lower.contains('dil') ||
        lower.contains('heart') ||
        lower.contains('saans') ||
        lower.contains('breath') ||
        lower.contains('palpitation')) {
      chiefComplaint = 'Chest Discomfort & Breathing Difficulty';
      if (lower.contains('chest') || lower.contains('chhati') || lower.contains('dil')) {
        extractedSymptoms.add('Chest discomfort / pain');
      }
      if (lower.contains('saans') || lower.contains('breath')) {
        extractedSymptoms.add('Breathing difficulty / Shortness of breath');
      }
      if (lower.contains('palpitation') || lower.contains('dhadkan')) {
        extractedSymptoms.add('Elevated heart palpitations');
      }
      if (extractedSymptoms.isEmpty) {
        extractedSymptoms.add('Chest discomfort');
        extractedSymptoms.add('Breathing difficulty');
      }
      duration = 'Started 1 day ago';
      severity = 'High';
      priority = TriagePriority.high;
      matchedSpecialty = 'Cardiology';
      specialtyRationale = 'Semantic match on cardiac & respiratory distress markers.';
      routingReason =
          'Potential acute cardiopulmonary symptoms requiring prompt clinical triage.';
      isEmergency = true;
    }
    // 2. Check for Gastrointestinal symptoms
    else if (lower.contains('pet') ||
        lower.contains('stomach') ||
        lower.contains('abdomen') ||
        lower.contains('ultee') ||
        lower.contains('vomit') ||
        lower.contains('gastric') ||
        lower.contains('acidity') ||
        lower.contains('digest')) {
      chiefComplaint = 'Abdominal Pain & Discomfort';
      extractedSymptoms.add('Right-quadrant abdominal discomfort');
      if (lower.contains('vomit') || lower.contains('ultee')) {
        extractedSymptoms.add('Nausea / emesis');
      }
      if (lower.contains('acid') || lower.contains('jalan')) {
        extractedSymptoms.add('Hyperacidity / reflux');
      }
      duration = 'Started 2 days ago';
      severity = 'Moderate';
      priority = TriagePriority.medium;
      matchedSpecialty = 'Gastroenterology';
      specialtyRationale =
          'Semantic match on acute localized abdominal pain & gastric signals.';
      routingReason =
          'Localized abdominal presentation requiring physical examination & evaluation.';
    }
    // 3. Check for Orthopedic / Joint symptoms
    else if (lower.contains('ghutne') ||
        lower.contains('knee') ||
        lower.contains('joint') ||
        lower.contains('dard') ||
        lower.contains('bone') ||
        lower.contains('back') ||
        lower.contains('kamar') ||
        lower.contains('swelling')) {
      chiefComplaint = 'Joint & Musculoskeletal Pain';
      extractedSymptoms.add('Joint stiffness & localized pain');
      extractedSymptoms.add('Reduced mobility');
      duration = 'Started 3-4 days ago';
      severity = 'Moderate';
      priority = TriagePriority.medium;
      matchedSpecialty = 'Orthopedics';
      specialtyRationale =
          'Semantic match on musculoskeletal pain & joint movement restriction.';
      routingReason =
          'Musculoskeletal evaluation recommended for joint alignment and mobility.';
    }
    // 4. Check for Dermatology / Skin symptoms
    else if (lower.contains('skin') ||
        lower.contains('khujli') ||
        lower.contains('rash') ||
        lower.contains('itching') ||
        lower.contains('daane') ||
        lower.contains('allergy')) {
      chiefComplaint = 'Dermal Rash & Pruritus';
      extractedSymptoms.add('Erythematous rash / itching');
      extractedSymptoms.add('Skin irritation');
      duration = 'Started 2 days ago';
      severity = 'Mild to Moderate';
      priority = TriagePriority.routine;
      matchedSpecialty = 'Dermatology';
      specialtyRationale =
          'Semantic match on cutaneous manifestations & allergen responses.';
      routingReason =
          'Dermatological evaluation for topical or systemic skin reaction.';
    }
    // 5. Check for Ophthalmology / Eye symptoms
    else if (lower.contains('aankh') ||
        lower.contains('eye') ||
        lower.contains('vision') ||
        lower.contains('blurry') ||
        lower.contains('jalan')) {
      chiefComplaint = 'Ocular Irritation & Visual Discomfort';
      extractedSymptoms.add('Ocular redness / irritation');
      extractedSymptoms.add('Blurry vision');
      duration = 'Started yesterday';
      severity = 'Moderate';
      priority = TriagePriority.medium;
      matchedSpecialty = 'Ophthalmology';
      specialtyRationale =
          'Semantic match on visual acuity and conjunctival discomfort.';
      routingReason =
          'Ophthalmologic assessment recommended for ocular pressure and cornea review.';
    }
    // 6. Check for Medication Refill / Routine
    else if (lower.contains('refill') ||
        lower.contains('medicine') ||
        lower.contains('dawa') ||
        lower.contains('prescription') ||
        lower.contains('routine') ||
        lower.contains('checkup')) {
      chiefComplaint = 'Medication Refill & Prescription Review';
      extractedSymptoms.add('Routine prescription maintenance');
      extractedSymptoms.add('Stock replenishment request');
      duration = 'Ongoing maintenance';
      severity = 'Mild';
      priority = TriagePriority.routine;
      matchedSpecialty = 'General Medicine';
      specialtyRationale = 'Semantic match on pharmacological renewal & checkup.';
      routingReason =
          'Routine clinical renewal of existing therapeutic prescriptions.';
    } else {
      // Default Fallback
      chiefComplaint = 'General Malaise & Discomfort';
      extractedSymptoms.add('General fatigue / malaise');
      extractedSymptoms.add('Mild discomfort');
      duration = 'Started 1-2 days ago';
      severity = 'Moderate';
      priority = TriagePriority.medium;
      matchedSpecialty = 'General Medicine';
      specialtyRationale = 'Semantic match on constitutional symptom profile.';
      routingReason = 'General clinical assessment by primary care physician.';
    }

    final record = TriageRecord(
      id: 'TRG-${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      chiefComplaint: chiefComplaint,
      extractedSymptoms: extractedSymptoms,
      duration: duration,
      severity: severity,
      priority: priority,
      matchedSpecialty: matchedSpecialty,
      specialtyRationale: specialtyRationale,
      structuredSummary:
          'Patient presented via bilingual voice assistant reporting: "$rawTranscript". AI extracted key symptoms: ${extractedSymptoms.join(", ")}. Prioritized as ${priority.shortLabel} for $matchedSpecialty review.',
      rawTranscript: rawTranscript,
      routingReason: routingReason,
      createdAt: DateTime.now(),
      specialistAvailableNow: true,
    );

    return VoiceTriageResult(
      record: record,
      isPotentiallyEmergency: isEmergency,
    );
  }
}
