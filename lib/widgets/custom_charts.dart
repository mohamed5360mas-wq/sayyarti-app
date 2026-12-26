import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GaugeRing extends StatelessWidget {
  final double progress; // 0.0 -> 1.0
  final double size;
  final double strokeWidth;
  final Color color;
  final String centerValue;
  final String centerLabel;

  const GaugeRing({
    super.key,
    required this.progress,
    this.size = 110,
    this.strokeWidth = 10,
    required this.color,
    required this.centerValue,
    required this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final trackColor = AppColors.border(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _GaugePainter(
              progress: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              color: color,
              trackColor: trackColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                centerValue,
                style: TextStyle(
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text(context),
                  height: 1.05,
                ),
              ),
              Text(
                centerLabel,
                style: TextStyle(
                  fontSize: size * 0.105,
                  color: AppColors.subtext(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  _GaugePainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      trackPaint,
    );

    if (progress > 0) {
      final activePaint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepTotal * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class TrendLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final String unit;
  final double height;

  const TrendLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.lineColor = AppColors.primary,
    this.unit = '',
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'أضف تفويلتين كاملتين على الأقل لعرض الرسم البياني',
            style: TextStyle(color: AppColors.subtext(context), fontSize: 12.5),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: const Size(double.infinity, double.infinity),
              painter: _LineChartPainter(
                values: values,
                lineColor: lineColor,
                gridColor: AppColors.border(context),
                textColor: AppColors.subtext(context),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels.length <= 6
                ? labels
                    .map((l) => Text(
                          l,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.subtext(context),
                          ),
                        ))
                    .toList()
                : [
                    Text(labels.first,
                        style: TextStyle(fontSize: 10.5, color: AppColors.subtext(context))),
                    Text(labels[labels.length ~/ 2],
                        style: TextStyle(fontSize: 10.5, color: AppColors.subtext(context))),
                    Text(labels.last,
                        style: TextStyle(fontSize: 10.5, color: AppColors.subtext(context))),
                  ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;

  _LineChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final pad = (maxV - minV) < 0.5 ? 1.0 : (maxV - minV) * 0.22;
    final lo = minV - pad;
    final hi = maxV + pad;
    final span = hi - lo;

    final leftPad = 36.0;
    final chartW = size.width - leftPad - 8;
    final chartH = size.height - 16;
    const topPad = 8.0;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i <= 2; i++) {
      final y = topPad + (chartH / 2) * i;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - 8, y), gridPaint);
      final val = hi - (span / 2) * i;
      tp.text = TextSpan(
        text: val.toStringAsFixed(1),
        style: TextStyle(color: textColor, fontSize: 10, fontFamily: 'Cairo'),
      );
      tp.layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final pts = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * i) / (values.length - 1);
      final y = topPad + chartH - ((values[i] - lo) / span) * chartH;
      pts.add(Offset(x, y));
    }

    if (pts.length >= 2) {
      final fillPath = Path()..moveTo(pts.first.dx, topPad + chartH);
      for (final p in pts) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(pts.last.dx, topPad + chartH);
      fillPath.close();

      final grad = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0.0),
        ],
      );
      canvas.drawPath(
        fillPath,
        Paint()..shader = grad.createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH)),
      );

      final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        linePath.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final p in pts) {
      canvas.drawCircle(p, 5, Paint()..color = lineColor);
      canvas.drawCircle(p, 2.3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.lineColor != lineColor;
}

class MonthlyBarChart extends StatelessWidget {
  final List<({String label, double total})> data;
  final double budget;
  final double height;

  const MonthlyBarChart({
    super.key,
    required this.data,
    required this.budget,
    this.height = 165,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold<double>(budget > 0 ? budget * 0.5 : 1000, (m, e) => math.max(m, e.total));
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: data.map((item) {
          final frac = maxVal > 0 ? (item.total / maxVal).clamp(0.04, 1.0) : 0.04;
          final over = budget > 0 && item.total > budget;
          final color = over ? AppColors.danger : AppColors.primary;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    item.total >= 1000
                        ? '${(item.total / 1000).toStringAsFixed(1)}ك'
                        : item.total.round().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.subtext(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: frac,
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 32, minHeight: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [color, color.withValues(alpha: 0.45)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.subtext(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class DonutChart extends StatelessWidget {
  final Map<String, double> slices;
  final double size;

  const DonutChart({super.key, required this.slices, this.size = 135});

  static const palette = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.warning,
    AppColors.danger,
    AppColors.purple,
    Color(0xFF14B8A6),
    Color(0xFFF43F5E),
    Color(0xFF84CC16),
  ];

  @override
  Widget build(BuildContext context) {
    final total = slices.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text('لا توجد مصاريف', style: TextStyle(color: AppColors.subtext(context), fontSize: 12)),
        ),
      );
    }
    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _DonutPainter(
                  values: slices.values.toList(),
                  total: total,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    total.round().toString(),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  Text(
                    'ج.م',
                    style: TextStyle(fontSize: 11, color: AppColors.subtext(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: slices.entries.toList().asMap().entries.map((entry) {
              final idx = entry.key;
              final e = entry.value;
              final pct = ((e.value / total) * 100).round();
              final c = palette[idx % palette.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: TextStyle(fontSize: 12, color: AppColors.subtext(context), fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final double total;

  _DonutPainter({required this.values, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 18.0;
    final radius = (size.width - stroke) / 2;
    double start = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * math.pi * 2;
      final paint = Paint()
        ..color = DonutChart.palette[i % DonutChart.palette.length]
        ..strokeWidth = stroke
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        math.max(0.02, sweep - 0.03),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.values != values;
}
