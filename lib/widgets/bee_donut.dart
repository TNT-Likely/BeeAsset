// BeeDonut —— 环形配置饼图。
// 对应设计稿 primitives.jsx 里的 BDonut。
// 实现用 CustomPainter，不引 fl_chart —— 配色和圆角需要精细控制。

import 'dart:math' as math;

import 'package:flutter/material.dart';

class BeeDonutSegment {
  final double value;
  final Color color;
  const BeeDonutSegment({required this.value, required this.color});
}

class BeeDonut extends StatelessWidget {
  final List<BeeDonutSegment> segments;

  /// 图的直径。默认 96。
  final double size;

  /// 环宽（描边）。默认 14。
  final double stroke;

  /// 中心显示的 widget（如总金额）。
  final Widget? center;

  /// 片段之间的小间隙（角度），默认 0（无间隙）。
  final double gap;

  const BeeDonut({
    super.key,
    required this.segments,
    this.size = 96,
    this.stroke = 14,
    this.center,
    this.gap = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              segments: segments,
              stroke: stroke,
              gap: gap,
            ),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<BeeDonutSegment> segments;
  final double stroke;
  final double gap;

  _DonutPainter({
    required this.segments,
    required this.stroke,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;

    final total = segments.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return;

    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    var start = -math.pi / 2; // 从 12 点方向开始
    for (final seg in segments) {
      final sweep = (seg.value / total) * (math.pi * 2) - gap;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.segments != segments || old.stroke != stroke || old.gap != gap;
}
