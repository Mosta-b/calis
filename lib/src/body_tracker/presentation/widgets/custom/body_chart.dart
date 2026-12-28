import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/core/helpers/formatters.dart';

class BodyChartPoint {
  const BodyChartPoint({required this.date, required this.value});

  final DateTime date;
  final double value;
}

/// A compact line chart for body weight or body fat.
///
/// Drawn with a CustomPainter so it stays offline and needs no chart package.
class BodyChart extends StatelessWidget {
  const BodyChart({
    super.key,
    required this.points,
    required this.color,
    required this.unit,
    this.height = 232,
  });

  /// Oldest first.
  final List<BodyChartPoint> points;
  final Color color;
  final String unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BodyChartPainter(points: points, color: color, unit: unit),
      ),
    );
  }
}

class _BodyChartPainter extends CustomPainter {
  _BodyChartPainter({
    required this.points,
    required this.color,
    required this.unit,
  });

  final List<BodyChartPoint> points;
  final Color color;
  final String unit;

  static const double _left = 42;
  static const double _right = 12;
  static const double _top = 36;
  static const double _bottom = 30;

  TextPainter _text(
    String text, {
    required Color color,
    double size = 10.5,
    FontWeight weight = FontWeight.w500,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          fontFamily: 'Barlow',
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      final empty = _text(
        'Log a check-in to see your trend.',
        color: AppColors.muted,
        size: 13,
      );
      empty.paint(
        canvas,
        Offset(
          (size.width - empty.width) / 2,
          (size.height - empty.height) / 2,
        ),
      );
      return;
    }

    final plotLeft = _left;
    final plotRight = size.width - _right;
    final plotTop = _top;
    final plotBottom = size.height - _bottom;
    final plotWidth = math.max(1.0, plotRight - plotLeft);
    final plotHeight = math.max(1.0, plotBottom - plotTop);

    var minValue = points.first.value;
    var maxValue = points.first.value;
    for (final point in points) {
      minValue = math.min(minValue, point.value);
      maxValue = math.max(maxValue, point.value);
    }
    final spread = maxValue - minValue;
    final padding = spread < 0.01
        ? math.max(0.5, maxValue.abs() * 0.01)
        : spread * 0.22;
    final low = minValue - padding;
    final high = maxValue + padding;
    final range = math.max(0.0001, high - low);

    double yFor(double value) =>
        plotBottom - ((value - low) / range) * plotHeight;
    double xFor(int index) => points.length == 1
        ? (plotLeft + plotRight) / 2
        : plotLeft + (index / (points.length - 1)) * plotWidth;

    // Horizontal guides and value labels.
    final gridPaint = Paint()
      ..color = AppColors.stroke.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    for (final step in const [0.0, 0.5, 1.0]) {
      final y = plotTop + step * plotHeight;
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), gridPaint);
      final value = high - step * range;
      final label = _text(
        formatMetricNumber(value, decimals: range < 10 ? 1 : 0),
        color: AppColors.muted.withValues(alpha: 0.9),
        size: 10.5,
      );
      label.paint(
        canvas,
        Offset(math.max(0, plotLeft - label.width - 8), y - label.height / 2),
      );
    }

    final offsets = <Offset>[
      for (var i = 0; i < points.length; i++)
        Offset(xFor(i), yFor(points[i].value)),
    ];

    Path? linePath;
    if (offsets.length > 1) {
      linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        final previous = offsets[i - 1];
        final current = offsets[i];
        final controlX = (previous.dx + current.dx) / 2;
        linePath.cubicTo(
          controlX,
          previous.dy,
          controlX,
          current.dy,
          current.dx,
          current.dy,
        );
      }

      // Soft fill under the line.
      final fillPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, plotBottom)
        ..lineTo(offsets.first.dx, plotBottom)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTRB(plotLeft, plotTop, plotRight, plotBottom));
      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    }

    // Point markers.
    final outerPaint = Paint()..color = AppColors.bg;
    final borderPaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final dotPaint = Paint()..color = color;
    for (final offset in offsets) {
      canvas.drawCircle(offset, 5, outerPaint);
      canvas.drawCircle(offset, 5, borderPaint);
      canvas.drawCircle(offset, 3.1, dotPaint);
    }

    // X-axis labels: first, middle and last date.
    final labelIndices = <int>{0, points.length - 1};
    if (points.length > 2) labelIndices.add(points.length ~/ 2);
    final sortedIndices = labelIndices.toList()..sort();
    for (final index in sortedIndices) {
      final label = _text(
        formatMonthDay(points[index].date),
        color: AppColors.muted,
        size: 10.5,
      );
      final rawX = offsets[index].dx - label.width / 2;
      final x = rawX.clamp(0.0, math.max(0.0, size.width - label.width));
      label.paint(canvas, Offset(x.toDouble(), plotBottom + 11));
    }

    // Latest value tag above the last point.
    final last = offsets.last;
    final tagText = _text(
      '${formatMetricNumber(points.last.value)} $unit',
      color: AppColors.ink,
      size: 11.5,
      weight: FontWeight.w700,
    );
    final tagWidth = tagText.width + 16;
    final tagHeight = tagText.height + 10;
    final tagX = (last.dx - tagWidth / 2)
        .clamp(0.0, math.max(0.0, size.width - tagWidth))
        .toDouble();
    var tagY = last.dy - tagHeight - 11;
    if (tagY < 2) tagY = last.dy + 12;
    final tagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tagX, tagY, tagWidth, tagHeight),
      const Radius.circular(9),
    );
    canvas.drawRRect(tagRect, Paint()..color = color);
    tagText.paint(canvas, Offset(tagX + 8, tagY + 5));
  }

  @override
  bool shouldRepaint(covariant _BodyChartPainter oldDelegate) {
    if (oldDelegate.color != color ||
        oldDelegate.unit != unit ||
        oldDelegate.points.length != points.length) {
      return true;
    }
    for (var i = 0; i < points.length; i++) {
      if (oldDelegate.points[i].value != points[i].value ||
          oldDelegate.points[i].date != points[i].date) {
        return true;
      }
    }
    return false;
  }
}
