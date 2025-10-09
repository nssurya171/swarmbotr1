
import 'package:flutter/material.dart';
import 'dart:convert';

import '../models/robot.dart';

class GridPainter extends CustomPainter {
  final int gridSize;
  final double cellSize;
  final String obstacles;
  final String targets;
  final String initialRobots;
  final List<Robot> robots;
  final double animationValue;
  final bool useMockResponse;

  GridPainter({
    required this.gridSize,
    required this.cellSize,
    required this.obstacles,
    required this.targets,
    required this.initialRobots,
    required this.robots,
    required this.animationValue,
    required this.useMockResponse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw grid lines
    for (int i = 0; i <= gridSize; i++) {
      double pos = i * cellSize;
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), gridPaint);
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), gridPaint);
    }

    // Draw obstacles
    final obstaclePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    final obstaclesList = jsonDecode(obstacles) as List;
    for (var obstacle in obstaclesList) {
      final x = (obstacle[0] - 0.5) * cellSize;
      final y = (obstacle[1] - 0.5) * cellSize;
      canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: cellSize * 0.8, height: cellSize * 0.8),
          obstaclePaint);
    }

    // Draw targets
    final targetPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final targetsList = jsonDecode(targets) as List;
    for (var target in targetsList) {
      final x = (target[0] - 0.5) * cellSize;
      final y = (target[1] - 0.5) * cellSize;
      canvas.drawCircle(Offset(x, y), cellSize * 0.4, targetPaint);
      textPainter.text = TextSpan(
        text: target[2].toString(),
        style: const TextStyle(color: Colors.white, fontSize: 16),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }

    // Draw initial robots if no animation or empty robots
    if (robots.isEmpty || animationValue == 0.0) {
      final robotsList = jsonDecode(initialRobots) as List;
      for (int i = 0; i < robotsList.length; i++) {
        final robot = robotsList[i];
        final x = (robot[0] - 0.5) * cellSize;
        final y = (robot[1] - 0.5) * cellSize;
        final robotPaint = Paint()
          ..color = Colors.primaries[i % Colors.primaries.length]
          ..style = PaintingStyle.fill;
        final points = [
          Offset(x, y - cellSize * 0.4),
          Offset(x - cellSize * 0.4, y + cellSize * 0.4),
          Offset(x + cellSize * 0.4, y + cellSize * 0.4),
        ];
        canvas.drawPath(Path()..addPolygon(points, true), robotPaint);
        textPainter.text = TextSpan(
          text: robot[2].toString(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
      }
    }

    // Draw error message if robots is empty
    // if (robots.isEmpty && animationValue == 0.0) {
    //   textPainter.text = const TextSpan(
    //     text: 'Error: No robot paths available',
    //     style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
    //   );
    //   textPainter.layout();
    //   textPainter.paint(canvas, Offset(size.width / 2 - textPainter.width / 2, size.height / 2));
    // }

    // Draw animated robots
    for (int i = 0; i < robots.length; i++) {
      final robot = robots[i];
      if (robot.path.isEmpty) continue;
      final pathLength = robot.path.length - 1;
      final progress = animationValue * pathLength;
      final index = progress.floor();
      final fraction = progress - index;
      final currentPos = index < pathLength ? robot.path[index] : robot.path.last;
      final nextPos = index + 1 < robot.path.length ? robot.path[index + 1] : robot.path.last;
      final x = (currentPos[0] - 0.5) * cellSize * (1 - fraction) + (nextPos[0] - 0.5) * cellSize * fraction;
      final y = (currentPos[1] - 0.5) * cellSize * (1 - fraction) + (nextPos[1] - 0.5) * cellSize * fraction;
      final robotPaint = Paint()
        ..color = Colors.primaries[i % Colors.primaries.length]
        ..style = PaintingStyle.fill;
      final points = [
        Offset(x, y - cellSize * 0.4),
        Offset(x - cellSize * 0.4, y + cellSize * 0.4),
        Offset(x + cellSize * 0.4, y + cellSize * 0.4),
      ];
      canvas.drawPath(Path()..addPolygon(points, true), robotPaint);
      textPainter.text = TextSpan(
        text: 'R${robot.id}',
        style: const TextStyle(color: Colors.white, fontSize: 16),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }

    // Draw Mock/Real API indicator
    textPainter.text = TextSpan(
      text: useMockResponse ? 'Mock API' : 'Real API',
      style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(10, size.height - 20));
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.gridSize != gridSize ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.obstacles != obstacles ||
        oldDelegate.targets != targets ||
        oldDelegate.initialRobots != initialRobots ||
        oldDelegate.robots != robots ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.useMockResponse != useMockResponse;
  }
}
