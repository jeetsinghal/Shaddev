import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/patient.dart';
import '../../data/models/triage_record.dart';
import '../../providers/app_state_provider.dart';
import 'doctor_summary_dialog.dart';

class DoctorQueueScreen extends StatelessWidget {
  const DoctorQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    final patients = provider.filteredPatients;
    final activeFilter = provider.doctorQueueFilter;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Priority Filter Tabs
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Patient Queue',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 14),

                // Filter Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterTab(
                        context,
                        label: 'All',
                        count: provider.patientsQueue.length,
                        isSelected: activeFilter == null,
                        dotColor: null,
                        onTap: () => provider.setDoctorQueueFilter(null),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterTab(
                        context,
                        label: 'High',
                        count: provider.highPriorityCount,
                        isSelected: activeFilter == TriagePriority.high,
                        dotColor: AppColors.error,
                        onTap: () =>
                            provider.setDoctorQueueFilter(TriagePriority.high),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterTab(
                        context,
                        label: 'Medium',
                        count: provider.mediumPriorityCount,
                        isSelected: activeFilter == TriagePriority.medium,
                        dotColor: AppColors.tertiary,
                        onTap: () =>
                            provider.setDoctorQueueFilter(TriagePriority.medium),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterTab(
                        context,
                        label: 'Routine',
                        count: provider.routinePriorityCount,
                        isSelected: activeFilter == TriagePriority.routine,
                        dotColor: AppColors.secondary,
                        onTap: () => provider
                            .setDoctorQueueFilter(TriagePriority.routine),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0x22C5C5D3)),

          // Patient Queue List
          Expanded(
            child: patients.isEmpty
                ? const Center(
                    child: Text(
                      'No patients currently in this queue.',
                      style: TextStyle(color: AppColors.outline),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    itemCount: patients.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final patient = patients[index];
                      return _buildPatientCard(context, patient);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(
    BuildContext context, {
    required String label,
    required int count,
    required bool isSelected,
    required Color? dotColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.outlineVariant,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(50),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null && !isSelected) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              '$label ($count)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientCard(BuildContext context, Patient patient) {
    final isHigh = patient.priority == TriagePriority.high;
    final isMedium = patient.priority == TriagePriority.medium;

    final borderColor = isHigh
        ? AppColors.error
        : isMedium
            ? AppColors.tertiary
            : AppColors.secondary;

    final priorityBadgeBg = isHigh
        ? AppColors.error
        : isMedium
            ? AppColors.tertiaryContainer
            : AppColors.secondaryContainer;

    final priorityBadgeFg = isHigh
        ? Colors.white
        : isMedium
            ? AppColors.onTertiaryContainer
            : AppColors.onSecondaryContainer;

    final iconData = isHigh
        ? Icons.monitor_heart
        : isMedium
            ? Icons.air
            : Icons.medication;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33C5C5D3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Left Decorative Priority Border
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 6,
            child: Container(color: borderColor),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Info Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar Initials
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isHigh
                            ? AppColors.errorContainer
                            : AppColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          patient.initials,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isHigh
                                ? AppColors.onErrorContainer
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                patient.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: priorityBadgeBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  patient.priority.label.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: priorityBadgeFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(iconData, size: 16, color: borderColor),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Chief Complaint: ${patient.chiefComplaint}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Waiting: ${patient.waitingTime} • ${patient.locationOrRoom}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0x18C5C5D3)),
                const SizedBox(height: 12),

                // Action Buttons Row (Responsive Wrap)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isHigh
                            ? AppColors.primaryContainer
                            : AppColors.surfaceVariant,
                        foregroundColor: isHigh
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurface,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.summarize, size: 16),
                      label: const Text(
                        'Review AI Summary',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () {
                        DoctorSummaryDialog.show(context, patient);
                      },
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      onPressed: () {
                        context.read<AppStateProvider>().acceptPatient(patient.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Accepted ${patient.name} for Consultation!'),
                            backgroundColor: AppColors.secondary,
                          ),
                        );
                      },
                      child: const Text(
                        'Accept',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune,
                          size: 18, color: AppColors.onSurfaceVariant),
                      tooltip: 'Modify Priority',
                      onPressed: () {
                        DoctorSummaryDialog.show(context, patient);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.person_outline,
                          size: 18, color: AppColors.onSurfaceVariant),
                      tooltip: 'View Profile',
                      onPressed: () {
                        DoctorSummaryDialog.show(context, patient);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
