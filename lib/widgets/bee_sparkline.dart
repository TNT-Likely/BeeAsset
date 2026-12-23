// BeeSparkline —— 资产小型趋势折线。
// 设计稿对应：primitives.jsx 里的 BSpark 组件（小尺寸走势）。
//
// 故意不依赖 fl_chart —— sparkline 结构简单，直接用 CustomPainter 更快、更精准。

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

class BeeSparkline extends StatelessWidget {
  final List<double> data;

  /// 线条色。默认按涨跌自动：正 → green，负 → red。
  /// 显式指定会覆盖。
  final Color? color;

  /// 是否填充区域（色块下阴影，默认 true）。
  final bool filled;

  /// 线条粗细。默认 BeeStroke.normal。
  final double strokeWidth;

  final double width;
  final double height;

  const BeeSparkline({
    super.key,
    required this.data,
    this.color,
    this.filled = true,
    this.strokeWidth = BeeStroke.normal,
    this.width = 80,
    this.height = 26,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return SizedBox(width: width, height: height);

    final colors = context.beeColors;
    final trendUp = data.last >= data.first;
    final lineColor = color ?? (trendUp ? colors.green : colors.red);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          data: data,
          color: lineColor,
          filled: filled,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool filled;
  final double strokeWidth;

  _SparklinePainter({
    required this.data,
    required this.color,
    required this.filled,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final min = data.reduce((a, b) => a < b ? a : b);
    final max = data.reduce((a, b) => a > b ? a : b);
    final span = (max - min) == 0 ? 1 : (max - min);
    final step = size.width / (data.length - 1);

    final path = Path();
    final pts = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final y =
          size.height - ((data[i] - min) / span) * (size.height - 3) - 1.5;
      final p = Offset(i * step, y);
      pts.add(p);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    if (filled) {
      final area = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      final fillPaint = Paint()..color = color.withValues(alpha: 0.12);
      canvas.drawPath(area, fillPaint);
    }

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.data != data ||
      old.color != color ||
      old.filled != filled ||
      old.strokeWidth != strokeWidth;
}
