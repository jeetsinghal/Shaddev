import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_provider.dart';
import 'triage_summary_screen.dart';

class VoiceTriageDialog extends StatefulWidget {
  const VoiceTriageDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceTriageDialog(),
    );
  }

  @override
  State<VoiceTriageDialog> createState() => _VoiceTriageDialogState();
}

class _VoiceTriageDialogState extends State<VoiceTriageDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  bool _isListening = false;
  bool _isProcessing = false;
  String _activeTranscript = '';
  late AnimationController _waveformController;
  Timer? _speechSimulationTimer;

  final List<Map<String, String>> _samplePrompts = [
    {
      'title': 'Chest Pain & Breathing (Hindi)',
      'text': 'Mujhe kal se chest mein pain hai aur saans lene mein bhi dikkat ho rahi hai.',
      'tag': 'Cardiology 🔴',
    },
    {
      'title': 'Right Abdominal Pain (Hindi)',
      'text': 'Mere pet ke right side mein kal raat se bahut tez dard ho raha hai aur ultee bhi aa rahi hai.',
      'tag': 'Gastroenterology 🟡',
    },
    {
      'title': 'Knee Stiffness & Joint Pain',
      'text': 'I have severe pain and swelling in my right knee joint for the past 4 days.',
      'tag': 'Orthopedics 🟡',
    },
    {
      'title': 'Skin Rash & Allergic Itching',
      'text': 'I developed a red itchy rash across my arms since yesterday.',
      'tag': 'Dermatology 🟢',
    },
    {
      'title': 'Routine Medication Refill',
      'text': 'I need a routine refill prescription for my diabetes and hypertension medicines.',
      'tag': 'General Medicine 🟢',
    },
  ];

  @override
  void initState() {
    super.initState();
    _waveformController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveformController.dispose();
    _speechSimulationTimer?.cancel();
    _inputController.dispose();
    super.dispose();
  }

  void _simulateVoiceRecording(String text) {
    setState(() {
      _isListening = true;
      _activeTranscript = '';
      _inputController.text = '';
    });

    final words = text.split(' ');
    int index = 0;

    _speechSimulationTimer?.cancel();
    _speechSimulationTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (index < words.length) {
        setState(() {
          _activeTranscript += (index == 0 ? '' : ' ') + words[index];
          _inputController.text = _activeTranscript;
        });
        index++;
      } else {
        timer.cancel();
        setState(() {
          _isListening = false;
        });
        _completeTriage(_activeTranscript);
      }
    });
  }

  void _completeTriage(String transcript) async {
    if (transcript.trim().isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    final provider = context.read<AppStateProvider>();
    final result = provider.processVoiceTriage(transcript);

    setState(() {
      _isProcessing = false;
    });

    Navigator.of(context).pop(); // close modal
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TriageSummaryScreen(triage: result.record),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.record_voice_over, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Voice Triage Assistant',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onBackground,
                        ),
                      ),
                      Text(
                        'Bilingual Hindi / English clinical care navigation',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Assistant Avatar & Greeting Prompt
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x33C5C5D3)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.medical_information,
                              color: AppColors.onPrimaryContainer, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aarvi AI Care Assistant',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '“Namaste! Aapko kya problem ho rahi hai? Aap Hindi ya English mein bata sakte hain.”',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.onBackground,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tell us your main complaint, when it started, and any symptoms.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Animated Waveform or Listening State
                  Container(
                    height: 90,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _isListening
                          ? AppColors.secondaryContainer.withAlpha(40)
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isListening
                            ? AppColors.secondary
                            : const Color(0x33C5C5D3),
                      ),
                    ),
                    child: _isProcessing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Performing Semantic Symptom Extraction...',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          )
                        : _isListening
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  18,
                                  (index) => AnimatedBuilder(
                                    animation: _waveformController,
                                    builder: (context, child) {
                                      final wave = ((index % 5) + 1) * 6.0;
                                      final height = 15.0 +
                                          (_waveformController.value * wave * 2);
                                      return Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                                        width: 4,
                                        height: height.clamp(8.0, 55.0),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.mic,
                                      color: AppColors.outline.withAlpha(150),
                                      size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Tap a sample voice scenario below or type symptoms',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceVariant,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                  ),

                  const SizedBox(height: 16),

                  // Input Box for manual typing or captured text
                  TextField(
                    controller: _inputController,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.onBackground,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Voice speech transcript will appear here, or type your symptoms...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: AppColors.outline,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0x33C5C5D3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0x33C5C5D3)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                        onPressed: () => _completeTriage(_inputController.text),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Sample Voice Prompts (Bilingual Examples)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Try Voice Scenarios (Hindi / English)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _samplePrompts.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _samplePrompts[index];
                      return Material(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _simulateVoiceRecording(item['text']!),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0x22C5C5D3)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryContainer.withAlpha(50),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.play_arrow_rounded,
                                      color: AppColors.secondary, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item['title']!,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceContainerHigh,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item['tag']!,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item['text']!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                        maxLines: 2,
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
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
