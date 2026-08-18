import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/patient.dart';
import '../../data/models/triage_record.dart';
import '../../providers/app_state_provider.dart';

class DoctorSummaryDialog extends StatefulWidget {
  final Patient patient;

  const DoctorSummaryDialog({super.key, required this.patient});

  static Future<void> show(BuildContext context, Patient patient) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DoctorSummaryDialog(patient: patient),
    );
  }

  @override
  State<DoctorSummaryDialog> createState() => _DoctorSummaryDialogState();
}

class _DoctorSummaryDialogState extends State<DoctorSummaryDialog> {
  late TriagePriority _currentPriority;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _rxNameCtrl = TextEditingController();
  final TextEditingController _rxDoseCtrl = TextEditingController();
  final TextEditingController _rxTimeCtrl = TextEditingController(text: '9:00 PM');
  bool _isPrescribing = false;

  @override
  void initState() {
    super.initState();
    _currentPriority = widget.patient.priority;
    _notesController.text = widget.patient.doctorNotes ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    _rxNameCtrl.dispose();
    _rxDoseCtrl.dispose();
    _rxTimeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final triage = widget.patient.activeTriage;

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: AppColors.surfaceBright,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _getPriorityBgColor(_currentPriority),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.patient.initials,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.patient.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onBackground,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${widget.patient.age}y, ${widget.patient.gender})',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Location: ${widget.patient.locationOrRoom} • Waiting: ${widget.patient.waitingTime}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.onSurfaceVariant),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0x22C5C5D3)),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AI CLINICAL SUMMARY BANNER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x33C5C5D3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.psychology,
                                    color: AppColors.primary, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'AI CLINICAL SUMMARY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _getPriorityBgColor(_currentPriority),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _currentPriority.label.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          triage?.structuredSummary ??
                              'Patient presented with ${widget.patient.chiefComplaint}. Routine clinical assessment advised.',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.onBackground,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // EXTRACTED SYMPTOMS & ROUTING RATIONALE
                  if (triage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x33C5C5D3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Identified Clinical Signals',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: triage.extractedSymptoms.map((s) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0x22C5C5D3)),
                                ),
                                child: Text(
                                  s,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Specialist Route: ${triage.matchedSpecialty} • ${triage.routingReason}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ORIGINAL VOICE TRANSCRIPT
                  if (triage != null && triage.rawTranscript.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.record_voice_over,
                                  size: 16, color: AppColors.secondary),
                              SizedBox(width: 6),
                              Text(
                                'Patient Voice Input Transcript',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '“${triage.rawTranscript}”',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.onSurface,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // RELEVANT HISTORY & CURRENT MEDICATIONS
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x33C5C5D3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Medical Profile & Adherence',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'History: ${widget.patient.medicalHistory}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Active Meds: ${widget.patient.currentMedications.join(", ")}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Text(
                              'Medication Adherence: ',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.onSurfaceVariant),
                            ),
                            Text(
                              '${widget.patient.adherenceRate}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // HUMAN-IN-THE-LOOP PRIORITY OVERRIDE
                  const Text(
                    'Clinician Priority Decision (Human-in-the-loop Override)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildPriorityChoice(
                        TriagePriority.high,
                        'HIGH',
                        AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityChoice(
                        TriagePriority.medium,
                        'MEDIUM',
                        AppColors.tertiary,
                      ),
                      const SizedBox(width: 8),
                      _buildPriorityChoice(
                        TriagePriority.routine,
                        'ROUTINE',
                        AppColors.secondary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // DOCTOR CLINICAL NOTES
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Doctor Clinical Notes / Diagnosis Remarks',
                      hintText: 'e.g. ECG ordered, troponin test, follow-up in 3 days...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ISSUE NEW PRESCRIPTION (COLLAPSIBLE / EXPANDABLE)
                  if (!_isPrescribing) ...[
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Prescription & Dosage'),
                      onPressed: () => setState(() => _isPrescribing = true),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0x22C5C5D3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'New Prescription Entry',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _rxNameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Medicine Name',
                                    hintText: 'e.g. Amoxicillin',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _rxDoseCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Dosage / Timing',
                                    hintText: 'e.g. 500mg @ 9:00 PM',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    setState(() => _isPrescribing = false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  if (_rxNameCtrl.text.trim().isNotEmpty) {
                                    context
                                        .read<AppStateProvider>()
                                        .addDoctorPrescription(
                                          name: _rxNameCtrl.text.trim(),
                                          dosage: _rxDoseCtrl.text.trim().isEmpty
                                              ? '1 Tab'
                                              : _rxDoseCtrl.text.trim(),
                                          scheduledTime: _rxTimeCtrl.text.trim(),
                                          instructions: 'Take as prescribed',
                                          frequency: '2 times/day',
                                          durationDays: 7,
                                          totalStock: 20,
                                        );
                                    setState(() {
                                      _isPrescribing = false;
                                      _rxNameCtrl.clear();
                                      _rxDoseCtrl.clear();
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Prescription issued & synced with patient dashboard!'),
                                        backgroundColor: AppColors.secondary,
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Save Rx'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // FINAL ACTION BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            context.read<AppStateProvider>().updatePatientPriority(
                                  widget.patient.id,
                                  _currentPriority,
                                  note: _notesController.text.trim(),
                                );
                            Navigator.of(context).pop();
                          },
                          child: const Text('Save & Update Priority'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final provider = context.read<AppStateProvider>();
                            provider.updatePatientPriority(
                              widget.patient.id,
                              _currentPriority,
                              note: _notesController.text.trim(),
                            );
                            provider.acceptPatient(widget.patient.id);
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Accepted ${widget.patient.name} for Consultation!'),
                                backgroundColor: AppColors.secondary,
                              ),
                            );
                          },
                          child: const Text('Accept Patient'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChoice(
    TriagePriority priority,
    String label,
    Color color,
  ) {
    final isSelected = _currentPriority == priority;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentPriority = priority),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : const Color(0x33C5C5D3),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Color _getPriorityBgColor(TriagePriority p) {
    switch (p) {
      case TriagePriority.high:
        return AppColors.error;
      case TriagePriority.medium:
        return AppColors.tertiary;
      case TriagePriority.routine:
        return AppColors.secondary;
    }
  }
}
