import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_provider.dart';

class WellbeingScreen extends StatefulWidget {
  const WellbeingScreen({super.key});

  @override
  State<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends State<WellbeingScreen> {
  int _selectedMood = 3;
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, dynamic>> _moods = [
    {'level': 1, 'icon': Icons.sentiment_very_dissatisfied, 'label': 'Overwhelmed', 'color': AppColors.error},
    {'level': 2, 'icon': Icons.sentiment_dissatisfied, 'label': 'Low Energy', 'color': Colors.orange},
    {'level': 3, 'icon': Icons.sentiment_neutral, 'label': 'Neutral', 'color': AppColors.tertiary},
    {'level': 4, 'icon': Icons.sentiment_satisfied, 'label': 'Good', 'color': AppColors.secondary},
    {'level': 5, 'icon': Icons.sentiment_very_satisfied, 'label': 'Energized', 'color': Colors.green},
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppStateProvider>();
    final history = provider.wellbeingHistory;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                const Text(
                  'Daily Wellbeing Check-in',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onBackground,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Silent Spiral — A gentle space to reflect on your daily rhythm and mood.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                // Interactive Check-in Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x33C5C5D3)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(8),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'How are you feeling today?',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Mood Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _moods.map((m) {
                          final isSelected = _selectedMood == m['level'];
                          return GestureDetector(
                            onTap: () => setState(() => _selectedMood = m['level']),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (m['color'] as Color).withAlpha(30)
                                    : AppColors.surfaceContainerLow,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? (m['color'] as Color)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    m['icon'] as IconData,
                                    size: 32,
                                    color: isSelected
                                        ? (m['color'] as Color)
                                        : AppColors.outline,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          _moods.firstWhere((m) => m['level'] == _selectedMood)['label'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _moods.firstWhere((m) => m['level'] == _selectedMood)['color'] as Color,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Reflection Notes TextField
                      TextField(
                        controller: _noteController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText:
                              'Add a note if you want (e.g. "Feeling exhausted after work")...',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: AppColors.outline,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0x22C5C5D3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0x22C5C5D3)),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            final currentLabel = _moods.firstWhere(
                                (m) => m['level'] == _selectedMood)['label'] as String;
                            provider.addWellbeingCheckin(
                              _selectedMood,
                              currentLabel,
                              _noteController.text.trim(),
                            );
                            _noteController.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Thank you for reflecting today.'),
                                backgroundColor: AppColors.secondary,
                              ),
                            );
                          },
                          child: const Text(
                            'Save Reflection',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Recent Reflections
                const Text(
                  'Past Reflections',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),

                const SizedBox(height: 12),

                if (history.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.center,
                    child: const Text(
                      'No check-ins recorded yet.',
                      style: TextStyle(color: AppColors.outline),
                    ),
                  )
                else
                  ...history.map(
                    (entry) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0x33C5C5D3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      entry.moodLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat('MMM d, h:mm a').format(entry.date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (entry.patientNote.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              '“${entry.patientNote}”',
                              style: const TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer.withAlpha(40),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.auto_awesome,
                                    size: 14, color: AppColors.secondary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    entry.aiReflection,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
