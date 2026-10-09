import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';

/// PairUp logo: two white hearts (the right one raised) on a rounded-square gradient.
///
/// Set [showWordmark] to add the "PairUp" wordmark beside the mark. Use [onGradient]
/// when the logo sits on the brand gradient (splash, login): the tile turns translucent
/// white and the wordmark white.
class PairUpLogo extends StatelessWidget {
  const PairUpLogo({
    super.key,
    this.size = 64,
    this.showWordmark = false,
    this.onGradient = false,
    this.wordmarkColor = PairUpColors.ink,
  });

  /// Width and height of the heart mark.
  final double size;
  final bool showWordmark;
  final bool onGradient;

  /// Colour of "Pair" in the wordmark; ignored when [onGradient] is true.
  final Color wordmarkColor;

  @override
  Widget build(BuildContext context) {
    final mark = CustomPaint(
      size: Size.square(size),
      painter: _PairUpLogoPainter(onGradient: onGradient),
    );
    if (!showWordmark) return mark;

    final style = PairUpTextStyles.wordmark.copyWith(fontSize: size * 0.5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.22),
        Text('Pair', style: style.copyWith(color: onGradient ? PairUpColors.onBrand : wordmarkColor)),
        if (onGradient)
          Text('Up', style: style.copyWith(color: PairUpColors.onBrand))
        else
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => PairUpColors.brandGradient.createShader(bounds),
            child: Text('Up', style: style.copyWith(color: PairUpColors.onBrand)),
          ),
      ],
    );
  }
}

/// Paints the mark from `docs/assets/pairup-logo-source.html` (160 × 160 viewBox).
class _PairUpLogoPainter extends CustomPainter {
  const _PairUpLogoPainter({required this.onGradient});

  final bool onGradient;

  static const _viewBox = 160.0;
  static const _heartScale = 2.3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final scale = size.width / _viewBox;
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(40 * scale));

    final tilePaint = Paint();
    if (onGradient) {
      tilePaint.color = PairUpColors.onBrand.withValues(alpha: 0.2);
    } else {
      tilePaint.shader = PairUpColors.brandGradient.createShader(rect);
    }
    canvas.drawRRect(tile, tilePaint);

    canvas.scale(scale);
    // Left heart, lower and translucent.
    _drawHeart(canvas, const Offset(62, 92), PairUpColors.onBrand.withValues(alpha: 0.55));
    // Right heart, raised — the "Up".
    _drawHeart(canvas, const Offset(98, 72), PairUpColors.onBrand);
  }

  void _drawHeart(Canvas canvas, Offset center, Color color) {
    final heart = Path()
      ..moveTo(0, 12)
      ..cubicTo(-18, 0, -22, -14, -12, -20)
      ..cubicTo(-6, -24, 0, -20, 0, -14)
      ..cubicTo(0, -20, 6, -24, 12, -20)
      ..cubicTo(22, -14, 18, 0, 0, 12)
      ..close();

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(_heartScale)
      ..drawPath(heart, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_PairUpLogoPainter oldDelegate) => oldDelegate.onGradient != onGradient;
}
