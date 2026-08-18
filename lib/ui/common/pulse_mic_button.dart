import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class PulseMicButton extends StatefulWidget {
  final VoidCallback onTap;
  final double size;
  final bool isListening;

  const PulseMicButton({
    super.key,
    required this.onTap,
    this.size = 120,
    this.isListening = false,
  });

  @override
  State<PulseMicButton> createState() => _PulseMicButtonState();
}

class _PulseMicButtonState extends State<PulseMicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          width: widget.size * 2.2,
          height: widget.size * 2.2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Pulse Ring 1
              _buildPulseRing(
                delayFraction: 0.0,
                baseColor: AppColors.secondaryContainer.withAlpha(50),
                scaleMultiplier: 2.1,
              ),
              // Middle Pulse Ring 2
              _buildPulseRing(
                delayFraction: 0.25,
                baseColor: AppColors.secondaryFixed.withAlpha(75),
                scaleMultiplier: 1.7,
              ),
              // Inner Pulse Ring 3
              _buildPulseRing(
                delayFraction: 0.5,
                baseColor: AppColors.secondaryContainer.withAlpha(120),
                scaleMultiplier: 1.35,
              ),

              // Main Button Canvas
              GestureDetector(
                onTap: widget.onTap,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.isListening
                        ? AppColors.error
                        : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (widget.isListening
                                ? AppColors.error
                                : AppColors.primary)
                            .withAlpha(90),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.isListening ? Icons.graphic_eq : Icons.mic,
                        color: AppColors.onPrimary,
                        size: widget.size * 0.42,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isListening ? 'Listening...' : 'Tap to speak',
                        style: TextStyle(
                          color: AppColors.onPrimary.withAlpha(230),
                          fontSize: widget.size * 0.11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPulseRing({
    required double delayFraction,
    required Color baseColor,
    required double scaleMultiplier,
  }) {
    final value = (_controller.value + delayFraction) % 1.0;
    final scale = 1.0 + (value * (scaleMultiplier - 1.0));
    final opacity = (1.0 - value).clamp(0.0, 1.0);

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: baseColor,
          ),
        ),
      ),
    );
  }
}
