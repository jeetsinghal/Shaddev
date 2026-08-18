import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_provider.dart';

class DesktopSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final AppMode currentMode;

  const DesktopSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.currentMode,
  });

  @override
  Widget build(BuildContext context) {
    final isPatient = currentMode == AppMode.patient;

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: AppColors.surfaceBright,
        border: Border(
          right: BorderSide(
            color: Color(0x22C5C5D3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Branding Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isPatient
                        ? AppColors.primaryContainer
                        : AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      isPatient
                          ? Icons.local_hospital
                          : Icons.health_and_safety,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shaddev Health',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      isPatient ? 'AI Patient Assistant' : 'Medical Care Suite',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0x18C5C5D3)),

          const SizedBox(height: 12),

          // Navigation Links
          if (isPatient) ...[
            _buildNavItem(
              index: 0,
              icon: Icons.home,
              label: 'Home',
              isSelected: selectedIndex == 0,
            ),
            _buildNavItem(
              index: 1,
              icon: Icons.calendar_today,
              label: 'Appointments',
              isSelected: selectedIndex == 1,
            ),
            _buildNavItem(
              index: 2,
              icon: Icons.medication,
              label: 'Medications',
              isSelected: selectedIndex == 2,
            ),
            _buildNavItem(
              index: 3,
              icon: Icons.favorite_border,
              label: 'Wellbeing Check-in',
              isSelected: selectedIndex == 3,
            ),
          ] else ...[
            _buildNavItem(
              index: 0,
              icon: Icons.group,
              label: 'Patient Queue',
              isSelected: selectedIndex == 0,
            ),
            _buildNavItem(
              index: 1,
              icon: Icons.event,
              label: 'Consultation Schedule',
              isSelected: selectedIndex == 1,
            ),
            _buildNavItem(
              index: 2,
              icon: Icons.analytics_outlined,
              label: 'Medication Adherence',
              isSelected: selectedIndex == 2,
            ),
            _buildNavItem(
              index: 3,
              icon: Icons.tune,
              label: 'Triage Rules & Settings',
              isSelected: selectedIndex == 3,
            ),
          ],

          const Spacer(),

          // Bottom Quick Info
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined,
                    color: AppColors.secondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Care Navigation AI',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        isPatient
                            ? 'Bilingual Voice Engine Active'
                            : 'Human-in-the-loop Active',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: isSelected ? AppColors.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onDestinationSelected(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? AppColors.onPrimaryContainer
                      : AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
