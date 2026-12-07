import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'kumi_mascot.dart';

class KumiSpeechBubble extends StatelessWidget {
  const KumiSpeechBubble({super.key, required this.text, this.onDismiss});

  final String text;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.outline),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500, height: 1.45),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: CustomPaint(
                size: const Size(18, 9),
                painter: _BubbleTailPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.surfaceAlt;
    final border = Paint()
      ..color = AppColors.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(0, size.height), Offset(size.width / 2, 0), border);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width, size.height),
      border,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KumiMascotCard extends StatelessWidget {
  const KumiMascotCard({
    super.key,
    required this.dialogText,
    required this.onTapMascot,
    this.showBubble = false,
    this.mood = KumiMood.idle,
  });

  final String? dialogText;
  final VoidCallback onTapMascot;
  final bool showBubble;
  final KumiMood mood;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.heroGradient,
        ),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.outline),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Decorative soft circles; kept subtle so they never distract.
          const Positioned(top: -18, right: -10, child: _SoftCircle(size: 90)),
          const Positioned(
            bottom: 8,
            left: -22,
            child: _SoftCircle(size: 64, opacity: 0.5),
          ),
          Column(
            children: [
              KumiMascot(size: 148, mood: mood, onTap: onTapMascot),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: showBubble && dialogText != null
                    ? KumiSpeechBubble(
                        key: ValueKey(dialogText),
                        text: dialogText!,
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          'Ketuk Kumi untuk menyapa',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, this.opacity = 0.7});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06 * opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}
