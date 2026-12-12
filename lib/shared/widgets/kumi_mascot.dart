import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';

enum KumiMood { idle, happy, sleepy }

/// Vector fox mascot drawn entirely with a [CustomPainter].
///
/// No external asset is required, so the illustration stays sharp at any size
/// and keeps the app bundle small.
class KumiMascot extends StatefulWidget {
  const KumiMascot({
    super.key,
    this.size = 140,
    this.mood = KumiMood.idle,
    this.onTap,
    this.interactive = true,
    this.semanticLabel = 'Kumi, ketuk untuk bicara',
  });

  final double size;
  final KumiMood mood;
  final VoidCallback? onTap;
  final bool interactive;
  final String semanticLabel;

  @override
  State<KumiMascot> createState() => _KumiMascotState();
}

class _KumiMascotState extends State<KumiMascot> with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _tapController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _idleController.stop();
    } else if (!_idleController.isAnimating) {
      _idleController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _tapController.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget mascot = CustomPaint(
      size: Size.square(widget.size),
      painter: _FoxPainter(mood: widget.mood),
    );

    if (!reduceMotion) {
      mascot = AnimatedBuilder(
        animation: _idleController,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_idleController.value);
          final offset = -3.5 * t;
          final scale = 1 + 0.008 * t;
          return Transform.translate(
            offset: Offset(0, offset),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: mascot,
      );

      mascot = AnimatedBuilder(
        animation: _tapController,
        builder: (context, child) {
          final t = _tapController.value;
          final scale = 1 + 0.055 * math.sin(t * math.pi);
          return Transform.scale(scale: scale, child: child);
        },
        child: mascot,
      );
    }

    final sized = SizedBox(
      width: widget.size,
      height: widget.size,
      child: mascot,
    );

    if (!widget.interactive) {
      return Semantics(label: widget.semanticLabel, image: true, child: sized);
    }

    return Semantics(
      label: widget.semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: sized,
      ),
    );
  }
}

class _FoxPainter extends CustomPainter {
  const _FoxPainter({required this.mood});

  final KumiMood mood;

  static const _innerEar = Color(0xFFE8B39F);
  static const _tongue = Color(0xFFE49187);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    final fox = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.foxLight, AppColors.fox],
      ).createShader(rect);
    final foxDark = Paint()..color = AppColors.foxDark;
    final cream = Paint()..color = AppColors.foxCream;
    final blush = Paint()..color = AppColors.primary.withValues(alpha: 0.22);

    // Soft ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.955),
        width: w * 0.44,
        height: h * 0.052,
      ),
      Paint()..color = AppColors.secondary.withValues(alpha: 0.07),
    );

    // Tail (behind the body), with a cream tip.
    final tail = Path()
      ..moveTo(w * 0.60, h * 0.88)
      ..quadraticBezierTo(w * 0.98, h * 0.95, w * 0.93, h * 0.66);
    canvas.drawPath(
      tail,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.foxLight, AppColors.fox],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.145
        ..strokeCap = StrokeCap.round,
    );
    final tailTip = Path()
      ..moveTo(w * 0.888, h * 0.848)
      ..quadraticBezierTo(w * 0.955, h * 0.80, w * 0.93, h * 0.66);
    canvas.drawPath(
      tailTip,
      Paint()
        ..color = AppColors.foxCream
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.145
        ..strokeCap = StrokeCap.round,
    );

    // Body.
    final body = Path()
      ..moveTo(w * 0.50, h * 0.52)
      ..cubicTo(w * 0.28, h * 0.52, w * 0.24, h * 0.72, w * 0.28, h * 0.85)
      ..cubicTo(w * 0.31, h * 0.94, w * 0.40, h * 0.965, w * 0.50, h * 0.965)
      ..cubicTo(w * 0.60, h * 0.965, w * 0.69, h * 0.94, w * 0.72, h * 0.85)
      ..cubicTo(w * 0.76, h * 0.72, w * 0.72, h * 0.52, w * 0.50, h * 0.52)
      ..close();
    canvas.drawPath(body, fox);

    // Cream chest.
    final belly = Path()
      ..moveTo(w * 0.50, h * 0.60)
      ..cubicTo(w * 0.40, h * 0.60, w * 0.36, h * 0.68, w * 0.37, h * 0.79)
      ..cubicTo(w * 0.38, h * 0.90, w * 0.44, h * 0.95, w * 0.50, h * 0.95)
      ..cubicTo(w * 0.56, h * 0.95, w * 0.62, h * 0.90, w * 0.63, h * 0.79)
      ..cubicTo(w * 0.64, h * 0.68, w * 0.60, h * 0.60, w * 0.50, h * 0.60)
      ..close();
    canvas.drawPath(belly, cream);

    // Front paws.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.40, h * 0.925),
        width: w * 0.145,
        height: h * 0.075,
      ),
      cream,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.60, h * 0.925),
        width: w * 0.145,
        height: h * 0.075,
      ),
      cream,
    );
    final pawLine = Paint()
      ..color = AppColors.foxDark.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.008
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.385, h * 0.918),
      Offset(w * 0.385, h * 0.938),
      pawLine,
    );
    canvas.drawLine(
      Offset(w * 0.615, h * 0.918),
      Offset(w * 0.615, h * 0.938),
      pawLine,
    );

    // Ears (outer + inner) sit behind the head.
    final leftEar = Path()
      ..moveTo(w * 0.21, h * 0.39)
      ..cubicTo(w * 0.17, h * 0.25, w * 0.20, h * 0.11, w * 0.27, h * 0.08)
      ..cubicTo(w * 0.35, h * 0.06, w * 0.41, h * 0.18, w * 0.45, h * 0.32)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.79, h * 0.39)
      ..cubicTo(w * 0.83, h * 0.25, w * 0.80, h * 0.11, w * 0.73, h * 0.08)
      ..cubicTo(w * 0.65, h * 0.06, w * 0.59, h * 0.18, w * 0.55, h * 0.32)
      ..close();
    canvas.drawPath(leftEar, fox);
    canvas.drawPath(rightEar, fox);

    final innerLeft = Path()
      ..moveTo(w * 0.265, h * 0.325)
      ..cubicTo(w * 0.245, h * 0.235, w * 0.255, h * 0.165, w * 0.28, h * 0.155)
      ..cubicTo(w * 0.315, h * 0.145, w * 0.355, h * 0.215, w * 0.375, h * 0.30)
      ..close();
    final innerRight = Path()
      ..moveTo(w * 0.735, h * 0.325)
      ..cubicTo(w * 0.755, h * 0.235, w * 0.745, h * 0.165, w * 0.72, h * 0.155)
      ..cubicTo(w * 0.685, h * 0.145, w * 0.645, h * 0.215, w * 0.625, h * 0.30)
      ..close();
    final innerEarPaint = Paint()..color = _innerEar;
    canvas.drawPath(innerLeft, innerEarPaint);
    canvas.drawPath(innerRight, innerEarPaint);

    // Head with soft cheek bumps.
    final head = Path()
      ..moveTo(w * 0.50, h * 0.13)
      ..cubicTo(w * 0.31, h * 0.13, w * 0.18, h * 0.24, w * 0.17, h * 0.41)
      ..cubicTo(w * 0.165, h * 0.53, w * 0.23, h * 0.61, w * 0.31, h * 0.64)
      ..cubicTo(w * 0.35, h * 0.69, w * 0.42, h * 0.715, w * 0.50, h * 0.715)
      ..cubicTo(w * 0.58, h * 0.715, w * 0.65, h * 0.69, w * 0.69, h * 0.64)
      ..cubicTo(w * 0.77, h * 0.61, w * 0.835, h * 0.53, w * 0.83, h * 0.41)
      ..cubicTo(w * 0.82, h * 0.24, w * 0.69, h * 0.13, w * 0.50, h * 0.13)
      ..close();
    canvas.drawPath(head, fox);

    // Cream face mask / muzzle.
    final mask = Path()
      ..moveTo(w * 0.50, h * 0.735)
      ..cubicTo(w * 0.41, h * 0.735, w * 0.34, h * 0.665, w * 0.32, h * 0.59)
      ..cubicTo(w * 0.30, h * 0.52, w * 0.37, h * 0.49, w * 0.45, h * 0.52)
      ..cubicTo(w * 0.48, h * 0.535, w * 0.52, h * 0.535, w * 0.55, h * 0.52)
      ..cubicTo(w * 0.63, h * 0.49, w * 0.70, h * 0.52, w * 0.68, h * 0.59)
      ..cubicTo(w * 0.66, h * 0.665, w * 0.59, h * 0.735, w * 0.50, h * 0.735)
      ..close();
    canvas.drawPath(mask, cream);

    // Blush.
    canvas.drawCircle(Offset(w * 0.305, h * 0.575), w * 0.048, blush);
    canvas.drawCircle(Offset(w * 0.695, h * 0.575), w * 0.048, blush);

    _paintEyes(canvas, w, h);
    _paintNoseAndMouth(canvas, w, h, foxDark);

    if (mood == KumiMood.sleepy) {
      _paintSleepMark(canvas, w, h);
    }
  }

  void _paintEyes(Canvas canvas, double w, double h) {
    final stroke = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;

    if (mood == KumiMood.happy) {
      // Closed, upward-curving happy eyes.
      for (final x in [0.385, 0.615]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * x, h * 0.45),
            width: w * 0.095,
            height: h * 0.075,
          ),
          math.pi,
          math.pi,
          false,
          stroke,
        );
      }
      return;
    }

    if (mood == KumiMood.sleepy) {
      // Droopy half-closed eyes.
      for (final x in [0.385, 0.615]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * x, h * 0.44),
            width: w * 0.085,
            height: h * 0.055,
          ),
          0,
          math.pi,
          false,
          stroke,
        );
      }
      return;
    }

    // Idle: round eyes with a highlight.
    final ink = Paint()..color = AppColors.secondary;
    final shine = Paint()..color = Colors.white;
    for (final x in [0.385, 0.615]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * 0.45),
          width: w * 0.072,
          height: h * 0.088,
        ),
        ink,
      );
      canvas.drawCircle(Offset(w * (x - 0.014), h * 0.436), w * 0.014, shine);
      canvas.drawCircle(Offset(w * (x + 0.014), h * 0.462), w * 0.006, shine);
    }
  }

  void _paintNoseAndMouth(Canvas canvas, double w, double h, Paint foxDark) {
    final nose = Path()
      ..moveTo(w * 0.470, h * 0.588)
      ..quadraticBezierTo(w * 0.50, h * 0.572, w * 0.530, h * 0.588)
      ..quadraticBezierTo(w * 0.50, h * 0.626, w * 0.470, h * 0.588)
      ..close();
    canvas.drawPath(nose, foxDark);

    final line = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012
      ..strokeCap = StrokeCap.round;

    if (mood == KumiMood.happy) {
      final mouthRect = Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.665),
        width: w * 0.105,
        height: h * 0.072,
      );
      canvas.drawOval(mouthRect, Paint()..color = AppColors.secondary);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.688),
          width: w * 0.058,
          height: h * 0.032,
        ),
        Paint()..color = _tongue,
      );
    } else if (mood == KumiMood.sleepy) {
      canvas.drawLine(
        Offset(w * 0.475, h * 0.648),
        Offset(w * 0.525, h * 0.648),
        line,
      );
    } else {
      final smile = Path()
        ..moveTo(w * 0.462, h * 0.642)
        ..quadraticBezierTo(w * 0.50, h * 0.676, w * 0.538, h * 0.642);
      canvas.drawPath(smile, line);
    }
  }

  void _paintSleepMark(Canvas canvas, double w, double h) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'z',
        style: TextStyle(
          color: AppColors.muted.withValues(alpha: 0.75),
          fontSize: w * 0.10,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(w * 0.80, h * 0.16));
    final painter2 = TextPainter(
      text: TextSpan(
        text: 'z',
        style: TextStyle(
          color: AppColors.muted.withValues(alpha: 0.5),
          fontSize: w * 0.07,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter2.paint(canvas, Offset(w * 0.88, h * 0.09));
  }

  @override
  bool shouldRepaint(covariant _FoxPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
