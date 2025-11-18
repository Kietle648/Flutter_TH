// lib/widgets/expense_pie_chart.dart
import 'dart:math';
import 'package:flutter/material.dart';

class ExpensePieChart extends StatelessWidget {
  final Map<String, double> dataByCategory;

  const ExpensePieChart({super.key, required this.dataByCategory});

  @override
  Widget build(BuildContext context) {
    if (dataByCategory.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu để vẽ biểu đồ'));
    }

    return SizedBox(
      height: 200,
      child: CustomPaint(
        painter: _PieChartPainter(dataByCategory),
        child: Center(
          child: Text(
            'Biểu đồ chi tiêu theo danh mục',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final Map<String, double> data;
  _PieChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold<double>(0, (p, e) => p + e);
    if (total == 0) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final center = rect.center;
    final radius = min(size.width, size.height) / 2 - 10;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30;

    double startRadian = -pi / 2;

    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.brown,
    ];

    int index = 0;
    data.forEach((key, value) {
      final sweep = (value / total) * 2 * pi;
      paint.color = colors[index % colors.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startRadian,
        sweep,
        false,
        paint,
      );

      startRadian += sweep;
      index++;
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
