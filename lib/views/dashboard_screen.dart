

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../viewmodels/swarm_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SwarmViewModel>(
      builder: (context, viewModel, child) {
        final robots = viewModel.robots;

        // Calculate steps per robot
        final stepsData = robots
            .asMap()
            .map((index, robot) => MapEntry(index, robot.path.length - 1))
            .values
            .toList();

        // Calculate successes and failures
        int successes = 0;
        int failures = 0;

        // Get target coordinates for each robot
        final targets = viewModel.robots.map((robot) {
          final robotData = jsonDecode(viewModel.initialRobots ?? '[]') as List;
          final targetData = jsonDecode(viewModel.targets ?? '[]') as List;
          final robotEntry = robotData.firstWhere(
            (r) => r[2] == 'R${robot.id}',
            orElse: () => [0, 0, '', ''],
          );
          final targetId = robotEntry[3];
          final target = targetData.firstWhere(
            (t) => t[2] == targetId,
            orElse: () => [0, 0, ''],
          );
          return [target[0], target[1]];
        }).toList();

        for (int i = 0; i < robots.length; i++) {
          final robot = robots[i];
          final path = robot.path;
          bool hasCollision = false;

          // Check for collisions with other robots' paths at the same step
          for (int j = 0; j < robots.length; j++) {
            if (i == j) continue;
            final otherPath = robots[j].path;
            for (int step = 0; step < path.length && step < otherPath.length; step++) {
              if (path[step][0] == otherPath[step][0] && path[step][1] == otherPath[step][1]) {
                hasCollision = true;
                print('Collision detected for Robot ${robot.id} at step $step: ${path[step]}');
                break;
              }
            }
            if (hasCollision) break;
          }

          // Check if robot reached its target
          bool reachedTarget = path.isNotEmpty &&
              path.last[0] == targets[i][0] &&
              path.last[1] == targets[i][1];
          
          print('Robot ${robot.id}: path=$path, target=[${targets[i][0]},${targets[i][1]}], reached=$reachedTarget, collision=$hasCollision');

          if (!hasCollision && reachedTarget) {
            successes++;
          } else {
            failures++;
            if (!reachedTarget) {
              print('Robot ${robot.id} failed to reach target: last=${path.last}, target=[${targets[i][0]},${targets[i][1]}]');
            }
          }
        }

        print('Dashboard: Successes=$successes, Failures=$failures');

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text(
              'Simulation Dashboard',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFFEF5350),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFE0B2), Color(0xFFFFEBEE)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Steps per Robot',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 300,
                    child: robots.isEmpty
                        ? const Center(child: Text('No data available'))
                        : LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: true),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 40,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: const TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        'R${value.toInt() + 1}',
                                        style: const TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                ),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              borderData: FlBorderData(show: true),
                              minX: 0,
                              maxX: robots.length - 1.0,
                              minY: 0,
                              maxY: (stepsData.isNotEmpty ? stepsData.reduce((a, b) => a > b ? a : b).toDouble() + 1 : 10),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: stepsData
                                      .asMap()
                                      .entries
                                      .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
                                      .toList(),
                                  isCurved: false,
                                  color: Colors.blue,
                                  barWidth: 4,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(show: false),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Success vs Failure',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 300,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            color: Colors.green,
                            value: successes.toDouble(),
                            title: 'Success ($successes)',
                            radius: 100,
                            titleStyle: const TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          PieChartSectionData(
                            color: Colors.red,
                            value: failures.toDouble(),
                            title: 'Failure ($failures)',
                            radius: 100,
                            titleStyle: const TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ],
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}



