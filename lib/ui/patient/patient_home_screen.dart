import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/triage_record.dart';
import '../../providers/app_state_provider.dart';
import '../common/pulse_mic_button.dart';
import 'voice_triage_dialog.dart';
import 'triage_summary_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;

  const PatientHomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    final activeTriage = provider.activeTriage;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),

                  // Greeting Section
                  const Text(
                    'Namaste! How are you feeling?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Hindi or English • Aapki bhasha mein baat karein',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Central Voice Interaction with Pulsating Rings
                  PulseMicButton(
                    onTap: () {
                      VoiceTriageDialog.show(context);
                    },
                    size: 110,
                  ),

                  const SizedBox(height: 36),

                  // Recent Symptoms Alert Card (Bento Style)
                  if (activeTriage != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x33C5C5D3)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryContainer.withAlpha(10),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          // Left priority color indicator bar
                          Positioned(
                            top: 0,
                            left: 0,
                            bottom: 0,
                            width: 6,
                            child: Container(
                              color: activeTriage.priority == TriagePriority.high
                                  ? AppColors.error
                                  : activeTriage.priority == TriagePriority.medium
                                      ? AppColors.tertiary
                                      : AppColors.secondary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: activeTriage.priority == TriagePriority.high
                                        ? AppColors.errorContainer
                                        : AppColors.surfaceContainerLow,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.warning_rounded,
                                    color: activeTriage.priority == TriagePriority.high
                                        ? AppColors.onErrorContainer
                                        : AppColors.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Text(
                                            'Recent Symptoms',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: activeTriage.priority ==
                                                      TriagePriority.high
                                                  ? AppColors.error
                                                  : AppColors.tertiary,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              activeTriage.priority.label
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${activeTriage.chiefComplaint}, ${activeTriage.duration.toLowerCase()}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => TriageSummaryScreen(
                                            triage: activeTriage),
                                      ),
                                    );
                                  },
                                  icon: const Text(
                                    'Review',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  label: const Icon(Icons.arrow_forward, size: 16),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 18),

                  // Quick Links Grid
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickLinkCard(
                          context,
                          icon: Icons.medication,
                          iconColor: AppColors.onSecondaryContainer,
                          iconBgColor: AppColors.secondaryContainer,
                          title: 'My Medications',
                          subtitle: '${provider.medications.where((m) => m.isDueNow).length} due today',
                          onTap: () => onNavigateTab(2), // Medications Tab
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildQuickLinkCard(
                          context,
                          icon: Icons.calendar_today,
                          iconColor: AppColors.onSurface,
                          iconBgColor: AppColors.surfaceContainerHigh,
                          title: 'Next Follow-up',
                          subtitle: 'Tomorrow, 10:00 AM',
                          onTap: () => onNavigateTab(1), // Appointments Tab
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Wellbeing Shortcut Card
                  _buildQuickLinkCard(
                    context,
                    icon: Icons.favorite_border,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.primaryContainer.withAlpha(40),
                    title: 'Daily Wellbeing Check-in',
                    subtitle: 'Track your mood & reflections with Silent Spiral companion',
                    onTap: () => onNavigateTab(3), // Wellbeing Tab
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickLinkCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x33C5C5D3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(5),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
