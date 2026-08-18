class WellbeingEntry {
  final String id;
  final DateTime date;
  final int moodLevel; // 1 to 5
  final String moodLabel; // "Very Low", "Low", "Neutral", "Good", "Great"
  final String patientNote;
  final String aiReflection;

  WellbeingEntry({
    required this.id,
    required this.date,
    required this.moodLevel,
    required this.moodLabel,
    required this.patientNote,
    required this.aiReflection,
  });
}
