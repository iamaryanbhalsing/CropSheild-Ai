import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/services/tts_service.dart';

class VoiceGuidanceButton extends ConsumerStatefulWidget {
  final String text;
  final String? label;
  final bool showLabel;
  final double size;

  const VoiceGuidanceButton({
    super.key,
    required this.text,
    this.label,
    this.showLabel = true,
    this.size = 48,
  });

  @override
  ConsumerState<VoiceGuidanceButton> createState() => _VoiceGuidanceButtonState();
}

class _VoiceGuidanceButtonState extends ConsumerState<VoiceGuidanceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleSpeaking() async {
    final tts = ref.read(ttsServiceProvider);
    
    setState(() {
      _isSpeaking = !_isSpeaking;
    });

    if (_isSpeaking) {
      _controller.repeat(reverse: true);
      await tts.speak(widget.text);
      // Auto-stop animation when done
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _isSpeaking) {
          setState(() {
            _isSpeaking = false;
          });
          _controller.stop();
          _controller.reset();
        }
      });
    } else {
      await tts.stop();
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleSpeaking,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: _isSpeaking
                ? AppColors.primary.withOpacity(0.2)
                : AppColors.muted,
            shape: BoxShape.circle,
          ),
          child: Icon(
            _isSpeaking ? Icons.volume_up : Icons.volume_off,
            color: _isSpeaking ? AppColors.primary : AppColors.textSecondary,
            size: widget.size * 0.6,
          ),
        ),
      ),
    );
  }
}

class VoiceGuidanceBar extends ConsumerWidget {
  final String text;
  final String? label;

  const VoiceGuidanceBar({
    super.key,
    required this.text,
    this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tts = ref.watch(ttsServiceProvider);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: AppRadius.radiusMd,
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.volume_up,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label ?? 'Voice Guidance',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              await tts.speak(text);
            },
            icon: const Icon(Icons.play_arrow, size: 20),
            label: const Text('Play'),
          ),
        ],
      ),
    );
  }
}
