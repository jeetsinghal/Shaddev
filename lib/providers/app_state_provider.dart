import 'package:flutter/foundation.dart';
import '../data/models/triage_record.dart';
import '../data/models/patient.dart';
import '../data/models/medication.dart';
import '../data/models/appointment.dart';
import '../data/models/wellbeing_entry.dart';
import '../data/services/voice_triage_service.dart';

enum AppMode {
  patient,
  doctor,
}

class AppStateProvider extends ChangeNotifier {
  AppMode _currentMode = AppMode.patient;
  AppMode get currentMode => _currentMode;

  // Selected language for voice
  String _selectedLanguage = 'hi-IN'; // 'hi-IN' or 'en-US'
  String get selectedLanguage => _selectedLanguage;

  // Current Logged-in Patient (Rahul S.)
  late Patient _currentPatient;
  Patient get currentPatient => _currentPatient;

  // Full Patient Queue for Doctor
  List<Patient> _patientsQueue = [];
  List<Patient> get patientsQueue => List.unmodifiable(_patientsQueue);

  // Filter for doctor queue
  TriagePriority? _doctorQueueFilter;
  TriagePriority? get doctorQueueFilter => _doctorQueueFilter;

  // Active / Latest Triage Record
  TriageRecord? _activeTriage;
  TriageRecord? get activeTriage => _activeTriage;

  // Patient's Medications
  List<Medication> _medications = [];
  List<Medication> get medications => List.unmodifiable(_medications);

  // Appointments
  List<Appointment> _appointments = [];
  List<Appointment> get appointments => List.unmodifiable(_appointments);

  // Wellbeing Entries
  List<WellbeingEntry> _wellbeingHistory = [];
  List<WellbeingEntry> get wellbeingHistory => List.unmodifiable(_wellbeingHistory);

  // Adherence Rate (e.g. 90%)
  int _adherenceRate = 90;
  int get adherenceRate => _adherenceRate;

  AppStateProvider() {
    _initializeDefaultData();
  }

  void _initializeDefaultData() {
    // Initial active triage for Rahul S.
    final initialTriage = TriageRecord(
      id: 'TRG-001',
      patientId: 'P-101',
      chiefComplaint: 'Chest Pain',
      extractedSymptoms: [
        'Chest discomfort',
        'Breathing difficulty',
        'Radiating left arm tightness',
      ],
      duration: 'Started 1 day ago',
      severity: 'High',
      priority: TriagePriority.high,
      matchedSpecialty: 'Cardiology',
      specialtyRationale: 'Semantic Matching via Shaddev AI',
      structuredSummary:
          'Patient Rahul S. reports chest discomfort and breathing difficulty starting 1 day ago. AI triage flagged cardiopulmonary risk markers requiring prompt clinician evaluation.',
      rawTranscript:
          'Mujhe kal se chest mein pain hai aur saans lene mein bhi dikkat ho rahi hai.',
      routingReason:
          'Potential acute cardiopulmonary symptoms requiring prompt clinical triage.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
      specialistAvailableNow: true,
    );

    _activeTriage = initialTriage;

    // Current Patient (Rahul S.)
    _currentPatient = Patient(
      id: 'P-101',
      name: 'Rahul S.',
      initials: 'RS',
      age: 42,
      gender: 'Male',
      contact: '+91 98765 43210',
      chiefComplaint: 'Chest Pain',
      priority: TriagePriority.high,
      waitingTime: '12 mins',
      locationOrRoom: 'Triage Room 2',
      medicalHistory: 'Hypertension (managed), Family history of CAD.',
      currentMedications: ['Amlodipine 5mg', 'Aspirin 75mg', 'Amoxicillin 500mg'],
      adherenceRate: 90,
      activeTriage: initialTriage,
      status: 'waiting',
    );

    // Initial Patient Queue for Doctor
    _patientsQueue = [
      _currentPatient,
      Patient(
        id: 'P-102',
        name: 'Elena K.',
        initials: 'EK',
        age: 35,
        gender: 'Female',
        contact: '+91 98112 33445',
        chiefComplaint: 'Shortness of Breath',
        priority: TriagePriority.medium,
        waitingTime: '24 mins',
        locationOrRoom: 'Waiting Area A',
        medicalHistory: 'Mild intermittent asthma.',
        currentMedications: ['Salbutamol Inhaler as needed'],
        adherenceRate: 85,
        activeTriage: TriageRecord(
          id: 'TRG-002',
          patientId: 'P-102',
          chiefComplaint: 'Shortness of Breath',
          extractedSymptoms: ['Exertional dyspnea', 'Wheezing'],
          duration: 'Started 2 days ago',
          severity: 'Moderate',
          priority: TriagePriority.medium,
          matchedSpecialty: 'Pulmonology',
          specialtyRationale: 'Semantic Matching via Shaddev AI',
          structuredSummary:
              'Patient Elena K. reports progressive shortness of breath and wheezing over the last 48 hours. Requires timely consultation.',
          rawTranscript:
              'I am feeling short of breath when climbing stairs since two days.',
          routingReason: 'Respiratory evaluation for airway hyper-reactivity.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
        ),
        status: 'waiting',
      ),
      Patient(
        id: 'P-103',
        name: 'Marcus J.',
        initials: 'MJ',
        age: 58,
        gender: 'Male',
        contact: '+91 98700 11223',
        chiefComplaint: 'Medication Refill & Review',
        priority: TriagePriority.routine,
        waitingTime: 'Scheduled: 10:30 AM',
        locationOrRoom: 'Telehealth',
        medicalHistory: 'Type 2 Diabetes Mellitus, Dyslipidemia.',
        currentMedications: ['Metformin 500mg', 'Atorvastatin 10mg'],
        adherenceRate: 94,
        activeTriage: TriageRecord(
          id: 'TRG-003',
          patientId: 'P-103',
          chiefComplaint: 'Medication Refill & Review',
          extractedSymptoms: ['Routine prescription renewal', 'Stable vitals'],
          duration: 'Ongoing 6 months',
          severity: 'Mild',
          priority: TriagePriority.routine,
          matchedSpecialty: 'General Medicine',
          specialtyRationale: 'Semantic Matching via Shaddev AI',
          structuredSummary:
              'Routine telehealth review for 3-month prescription refill. Blood sugar logs stable.',
          rawTranscript:
              'I need my routine refill for diabetes and cholesterol medicine.',
          routingReason: 'Routine prescription authorization & maintenance.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
        status: 'waiting',
      ),
      Patient(
        id: 'P-104',
        name: 'Priya Sharma',
        initials: 'PS',
        age: 28,
        gender: 'Female',
        contact: '+91 99223 88776',
        chiefComplaint: 'Acute Abdominal Pain',
        priority: TriagePriority.medium,
        waitingTime: '8 mins',
        locationOrRoom: 'Triage Room 4',
        medicalHistory: 'No chronic comorbidities.',
        currentMedications: ['None reported'],
        adherenceRate: 100,
        activeTriage: TriageRecord(
          id: 'TRG-004',
          patientId: 'P-104',
          chiefComplaint: 'Acute Abdominal Pain',
          extractedSymptoms: ['Right lower abdominal cramping', 'Nausea'],
          duration: 'Started 6 hours ago',
          severity: 'Moderate to High',
          priority: TriagePriority.medium,
          matchedSpecialty: 'Gastroenterology',
          specialtyRationale: 'Semantic Matching via Shaddev AI',
          structuredSummary:
              'Patient Priya reports localized right quadrant pain with nausea.',
          rawTranscript: 'Mere pet ke right side mein bahut tez dard ho raha hai.',
          routingReason: 'Clinical palpation and ultrasound recommendation.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
        ),
        status: 'waiting',
      ),
    ];

    // Initial Medications for Rahul S.
    _medications = [
      Medication(
        id: 'MED-1',
        name: 'Amoxicillin',
        dosage: '500mg (1 Tab)',
        instructions: 'Take 1 tablet with water after dinner',
        scheduledTime: '9:00 PM',
        isDueNow: true,
        isTakenToday: false,
        totalStock: 20,
        stockRemaining: 14,
        lowStockThreshold: 4,
        frequency: '2 times/day',
        durationDays: 7,
        prescribedDate: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Medication(
        id: 'MED-2',
        name: 'Paracetamol',
        dosage: '650mg (1 Tab)',
        instructions: 'Take as needed for pain / fever',
        scheduledTime: '2:00 PM',
        isDueNow: false,
        isTakenToday: true,
        totalStock: 30,
        stockRemaining: 12,
        lowStockThreshold: 6,
        frequency: 'As needed',
        durationDays: 10,
        prescribedDate: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Medication(
        id: 'MED-3',
        name: 'Medicine B (Atorvastatin)',
        dosage: '10mg (1 Tab)',
        instructions: 'Take 1 tablet before sleeping',
        scheduledTime: '10:00 PM',
        isDueNow: false,
        isTakenToday: false,
        totalStock: 30,
        stockRemaining: 4,
        lowStockThreshold: 5,
        frequency: 'Once daily',
        durationDays: 30,
        prescribedDate: DateTime.now().subtract(const Duration(days: 26)),
      ),
    ];

    // Initial Appointments
    _appointments = [
      Appointment(
        id: 'APT-1',
        patientId: 'P-101',
        patientName: 'Rahul S.',
        doctorName: 'Dr. Aarav Mehta (Cardiologist)',
        specialty: 'Cardiology',
        priority: TriagePriority.high,
        scheduledDateTime: DateTime.now().add(const Duration(hours: 1)),
        formattedTime: 'Today, 11:30 AM',
        consultationType: 'Fast-track Clinical Review',
      ),
      Appointment(
        id: 'APT-2',
        patientId: 'P-101',
        patientName: 'Rahul S.',
        doctorName: 'Dr. Sunita Rao (Internal Medicine)',
        specialty: 'Follow-up Consultation',
        priority: TriagePriority.routine,
        scheduledDateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
        formattedTime: 'Tomorrow, 10:00 AM',
        consultationType: 'In-Person',
      ),
    ];

    // Initial Wellbeing
    _wellbeingHistory = [
      WellbeingEntry(
        id: 'WB-1',
        date: DateTime.now().subtract(const Duration(days: 1)),
        moodLevel: 3,
        moodLabel: 'Neutral',
        patientNote: 'Feeling slightly tired today, but manageable.',
        aiReflection:
            'Thank you for sharing. Remember to stay hydrated and pace your activities today.',
      ),
    ];
  }

  // Set App Mode (Patient vs Doctor)
  void setMode(AppMode mode) {
    _currentMode = mode;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void setDoctorQueueFilter(TriagePriority? filter) {
    _doctorQueueFilter = filter;
    notifyListeners();
  }

  // Get filtered patient list for doctor
  List<Patient> get filteredPatients {
    var list = List<Patient>.from(_patientsQueue);
    // Sort by priority: High first, then Medium, then Routine
    list.sort((a, b) {
      final pOrder = {
        TriagePriority.high: 0,
        TriagePriority.medium: 1,
        TriagePriority.routine: 2,
      };
      return pOrder[a.priority]!.compareTo(pOrder[b.priority]!);
    });

    if (_doctorQueueFilter == null) {
      return list;
    }
    return list.where((p) => p.priority == _doctorQueueFilter).toList();
  }

  int get highPriorityCount =>
      _patientsQueue.where((p) => p.priority == TriagePriority.high).length;
  int get mediumPriorityCount =>
      _patientsQueue.where((p) => p.priority == TriagePriority.medium).length;
  int get routinePriorityCount =>
      _patientsQueue.where((p) => p.priority == TriagePriority.routine).length;

  /// Start Voice Triage Processing
  VoiceTriageResult processVoiceTriage(String transcript) {
    final result = VoiceTriageService.processVoiceInput(
      rawTranscript: transcript,
      patientId: _currentPatient.id,
    );

    _activeTriage = result.record;

    // Update patient record
    _currentPatient = _currentPatient.copyWith(
      chiefComplaint: result.record.chiefComplaint,
      priority: result.record.priority,
      activeTriage: result.record,
      waitingTime: 'Just now',
    );

    // Update in patient queue if exists or add
    final index = _patientsQueue.indexWhere((p) => p.id == _currentPatient.id);
    if (index >= 0) {
      _patientsQueue[index] = _currentPatient;
    } else {
      _patientsQueue.insert(0, _currentPatient);
    }

    notifyListeners();
    return result;
  }

  /// Book Smart Appointment based on clinical priority
  Appointment bookSmartAppointment(TriageRecord triage) {
    DateTime slotTime;
    String formattedTime;
    String consultType;

    if (triage.priority == TriagePriority.high) {
      slotTime = DateTime.now().add(const Duration(minutes: 30));
      formattedTime = 'Immediate Slot (Within 30 mins)';
      consultType = 'Fast-track Emergency / Clinical Review';
    } else if (triage.priority == TriagePriority.medium) {
      slotTime = DateTime.now().add(const Duration(hours: 4));
      formattedTime = 'Today, Priority Slot';
      consultType = 'In-Person Urgent Consultation';
    } else {
      slotTime = DateTime.now().add(const Duration(days: 1));
      formattedTime = 'Tomorrow, 10:00 AM';
      consultType = 'Routine Consultation';
    }

    final appointment = Appointment(
      id: 'APT-${DateTime.now().millisecondsSinceEpoch}',
      patientId: triage.patientId,
      patientName: _currentPatient.name,
      doctorName: 'Dr. Specialist (${triage.matchedSpecialty})',
      specialty: triage.matchedSpecialty,
      priority: triage.priority,
      scheduledDateTime: slotTime,
      formattedTime: formattedTime,
      consultationType: consultType,
    );

    _appointments.insert(0, appointment);
    notifyListeners();
    return appointment;
  }

  /// Mark Medication Taken
  void markMedicationTaken(String medId) {
    final index = _medications.indexWhere((m) => m.id == medId);
    if (index != -1) {
      final med = _medications[index];
      final newRemaining = (med.stockRemaining - 1).clamp(0, med.totalStock);
      _medications[index] = med.copyWith(
        isDueNow: false,
        isTakenToday: true,
        stockRemaining: newRemaining,
      );
      // Boost adherence score
      _adherenceRate = (_adherenceRate + 2).clamp(0, 100);
      _currentPatient = _currentPatient.copyWith(adherenceRate: _adherenceRate);
      notifyListeners();
    }
  }

  /// Refill / Order Medication Stock
  void refillMedication(String medId, {int count = 30}) {
    final index = _medications.indexWhere((m) => m.id == medId);
    if (index != -1) {
      final med = _medications[index];
      _medications[index] = med.copyWith(
        stockRemaining: med.stockRemaining + count,
        totalStock: med.totalStock + count,
      );
      notifyListeners();
    }
  }

  /// Doctor modifies priority (Human-in-the-loop override)
  void updatePatientPriority(String patientId, TriagePriority newPriority,
      {String? note}) {
    final index = _patientsQueue.indexWhere((p) => p.id == patientId);
    if (index != -1) {
      final updated = _patientsQueue[index].copyWith(
        priority: newPriority,
        doctorNotes: note ?? _patientsQueue[index].doctorNotes,
      );
      _patientsQueue[index] = updated;
      if (_currentPatient.id == patientId) {
        _currentPatient = updated;
      }
      notifyListeners();
    }
  }

  /// Doctor accepts patient
  void acceptPatient(String patientId) {
    final index = _patientsQueue.indexWhere((p) => p.id == patientId);
    if (index != -1) {
      final updated = _patientsQueue[index].copyWith(status: 'in-consultation');
      _patientsQueue[index] = updated;
      if (_currentPatient.id == patientId) {
        _currentPatient = updated;
      }
      notifyListeners();
    }
  }

  /// Doctor adds prescription
  void addDoctorPrescription({
    required String name,
    required String dosage,
    required String scheduledTime,
    required String instructions,
    required String frequency,
    required int durationDays,
    required int totalStock,
  }) {
    final newMed = Medication(
      id: 'MED-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      dosage: dosage,
      instructions: instructions,
      scheduledTime: scheduledTime,
      frequency: frequency,
      durationDays: durationDays,
      totalStock: totalStock,
      stockRemaining: totalStock,
      prescribedDate: DateTime.now(),
    );

    _medications.insert(0, newMed);

    // Update patient prescription list
    final List<String> currentList = List.from(_currentPatient.currentMedications);
    currentList.add('$name $dosage');
    _currentPatient = _currentPatient.copyWith(currentMedications: currentList);

    notifyListeners();
  }

  /// Add Silent Spiral Wellbeing Check-in
  void addWellbeingCheckin(int moodLevel, String moodLabel, String note) {
    String aiResponse =
        'Thank you for checking in. Tracking how you feel over time helps build awareness of your personal rhythm.';
    if (moodLevel <= 2) {
      aiResponse =
          'Your recent check-in shows a dip in mood or energy. It can be helpful to reflect on what changed, or consider reaching out to someone you trust.';
    } else if (moodLevel >= 4) {
      aiResponse =
          'Great to hear you are feeling positive today! Keep nurturing healthy habits and staying connected.';
    }

    final entry = WellbeingEntry(
      id: 'WB-${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      moodLevel: moodLevel,
      moodLabel: moodLabel,
      patientNote: note,
      aiReflection: aiResponse,
    );

    _wellbeingHistory.insert(0, entry);
    notifyListeners();
  }
}
