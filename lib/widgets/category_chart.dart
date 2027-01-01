import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/expense.dart';

/// Donut chart with a legend, drawn with CustomPainter instead of a package.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.totals});

  final Map<Category, int> totals;

  @override
  Widget build(BuildContext context) {
    final sum = totals.values.fold(0, (a, b) => a + b);
    return Row(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(painter: _DonutPainter(totals, sum)),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in totals.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      CircleAvatar(
                          radius: 5, backgroundColor: entry.key.color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.key.label)),
                      Text('${(entry.value * 100 / sum).round()}%'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.totals, this.sum);

  final Map<Category, int> totals;
  final int sum;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 22.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    var start = -math.pi / 2;
    for (final entry in totals.entries) {
      final sweep = entry.value / sum * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = entry.key.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.totals != totals;
}
