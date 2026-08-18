import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state_provider.dart';
import 'common/mode_switcher_bar.dart';
import 'common/desktop_sidebar.dart';
import 'patient/patient_home_screen.dart';
import 'patient/appointments_screen.dart';
import 'patient/medications_screen.dart';
import 'patient/wellbeing_screen.dart';
import 'patient/voice_triage_dialog.dart';
import 'doctor/doctor_queue_screen.dart';
import 'doctor/doctor_schedule_screen.dart';
import 'doctor/doctor_adherence_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _patientTabIndex = 0;
  int _doctorTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    final isPatient = provider.currentMode == AppMode.patient;
    final currentTabIndex = isPatient ? _patientTabIndex : _doctorTabIndex;

    final List<Widget> patientScreens = [
      PatientHomeScreen(
        onNavigateTab: (index) => setState(() => _patientTabIndex = index),
      ),
      const AppointmentsScreen(),
      const MedicationsScreen(),
      const WellbeingScreen(),
    ];

    final List<Widget> doctorScreens = [
      const DoctorQueueScreen(),
      const DoctorScheduleScreen(),
      const DoctorAdherenceScreen(),
      _buildDoctorSettingsView(context),
    ];

    final currentScreen = isPatient
        ? patientScreens[_patientTabIndex]
        : doctorScreens[_doctorTabIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ModeSwitcherBar(
        title: isPatient ? 'Shaddev Health' : 'Doctor Dashboard',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.primary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All triage notifications are up to date.'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;

          if (isWide) {
            return Row(
              children: [
                DesktopSidebar(
                  selectedIndex: currentTabIndex,
                  onDestinationSelected: (index) {
                    setState(() {
                      if (isPatient) {
                        _patientTabIndex = index;
                      } else {
                        _doctorTabIndex = index;
                      }
                    });
                  },
                  currentMode: provider.currentMode,
                ),
                Expanded(child: currentScreen),
              ],
            );
          } else {
            return currentScreen;
          }
        },
      ),
      // Floating Voice FAB for instant voice input anywhere in Patient Mode
      floatingActionButton: isPatient
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: const CircleBorder(),
              onPressed: () => VoiceTriageDialog.show(context),
              tooltip: 'Voice Triage',
              child: const Icon(Icons.mic, size: 26),
            )
          : null,
      bottomNavigationBar: MediaQuery.of(context).size.width < 840
          ? Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(color: Color(0x22C5C5D3), width: 1),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: isPatient
                        ? [
                            _buildBottomNavItem(
                              icon: Icons.home_outlined,
                              activeIcon: Icons.home,
                              label: 'Home',
                              isSelected: _patientTabIndex == 0,
                              onTap: () => setState(() => _patientTabIndex = 0),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.calendar_today_outlined,
                              activeIcon: Icons.calendar_today,
                              label: 'Appointments',
                              isSelected: _patientTabIndex == 1,
                              onTap: () => setState(() => _patientTabIndex = 1),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.medication_outlined,
                              activeIcon: Icons.medication,
                              label: 'Medications',
                              isSelected: _patientTabIndex == 2,
                              onTap: () => setState(() => _patientTabIndex = 2),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.favorite_border,
                              activeIcon: Icons.favorite,
                              label: 'Wellbeing',
                              isSelected: _patientTabIndex == 3,
                              onTap: () => setState(() => _patientTabIndex = 3),
                            ),
                          ]
                        : [
                            _buildBottomNavItem(
                              icon: Icons.group_outlined,
                              activeIcon: Icons.group,
                              label: 'Queue',
                              isSelected: _doctorTabIndex == 0,
                              onTap: () => setState(() => _doctorTabIndex = 0),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.event_outlined,
                              activeIcon: Icons.event,
                              label: 'Schedule',
                              isSelected: _doctorTabIndex == 1,
                              onTap: () => setState(() => _doctorTabIndex = 1),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.analytics_outlined,
                              activeIcon: Icons.analytics,
                              label: 'Adherence',
                              isSelected: _doctorTabIndex == 2,
                              onTap: () => setState(() => _doctorTabIndex = 2),
                            ),
                            _buildBottomNavItem(
                              icon: Icons.tune_outlined,
                              activeIcon: Icons.tune,
                              label: 'Settings',
                              isSelected: _doctorTabIndex == 3,
                              onTap: () => setState(() => _doctorTabIndex = 3),
                            ),
                          ],
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondaryContainer.withAlpha(80)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 22,
              color: isSelected
                  ? AppColors.onSecondaryContainer
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.onSecondaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorSettingsView(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Triage Engine & Clinical Rules',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage semantic mapping models, emergency escalation thresholds, and clinic preferences.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _buildSettingsTile(
                  'Semantic Triage Engine',
                  'Qdrant + Multilingual Embeddings (Hindi & English)',
                  Icons.psychology,
                  true,
                ),
                _buildSettingsTile(
                  'Emergency Care Routing',
                  'Instant escalation for chest pain, acute dyspnea, and severe vitals',
                  Icons.emergency,
                  true,
                ),
                _buildSettingsTile(
                  'Human-in-the-Loop Override',
                  'Clinicians retain 100% final authorization on urgency scoring and prescriptions',
                  Icons.gavel,
                  true,
                ),
                _buildSettingsTile(
                  'Medication Stock Refill Alerts',
                  'Automated threshold alerts when patient supply drops below 5 doses',
                  Icons.inventory,
                  true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
      String title, String subtitle, IconData icon, bool value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33C5C5D3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: AppColors.primary,
            onChanged: (v) {},
          ),
        ],
      ),
    );
  }
}
