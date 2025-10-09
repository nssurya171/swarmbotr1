

import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/robot.dart';
import 'dart:convert';

class SwarmViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  ApiService get apiService => _apiService; // Public getter
  List<Robot> robots = [];
  String? errorMessage;
  String? initialRobots;
  String? targets;

  void reset() {
    robots = [];
    errorMessage = null;
    initialRobots = null;
    targets = null;
    notifyListeners();
  }

  int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  Future<void> runSimulation({
    required int gridSize,
    required int robotCount,
    required String obstacles,
    required String targets,
    required String initialRobots,
    required bool useMockResponse,
  }) async {
    try {
      this.initialRobots = initialRobots;
      this.targets = targets;
      if (useMockResponse) {
        await Future.delayed(const Duration(seconds: 2));
        final robotsList = jsonDecode(initialRobots) as List;
        final targetsList = jsonDecode(targets) as List;
        final obstaclesList = jsonDecode(obstacles) as List;
        final data = robotsList.asMap().entries.map((entry) {
          final index = entry.key;
          final robot = entry.value;
          final target = targetsList.firstWhere(
            (t) => t[2] == robot[3],
            orElse: () {
              print('No target found for robot ${robot[2]} with targetId ${robot[3]}');
              return [robot[0], robot[1], robot[3]];
            },
          );
          final startX = _parseToInt(robot[0]);
          final startY = _parseToInt(robot[1]);
          final targetX = _parseToInt(target[0]);
          final targetY = _parseToInt(target[1]);
          final otherRobots = robotsList
              .asMap()
              .entries
              .where((e) => e.key != index)
              .map((e) => [_parseToInt(e.value[0]), _parseToInt(e.value[1])])
              .toList();
          final otherTargets = targetsList
              .where((t) => t[2] != robot[3])
              .map((t) => [_parseToInt(t[0]), _parseToInt(t[1])])
              .toList();
          final path = _generateMockPath(
            startX,
            startY,
            targetX,
            targetY,
            obstaclesList,
            otherRobots,
            otherTargets,
            gridSize,
          );
          print('Generated path for Robot ${index + 1}: $path');
          return {
            'id': index + 1,
            'path': path,
            'targetId': robot[3].toString(),
          };
        }).toList();
        print('Using mock response for runSimulation');
        robots = data
            .map<Robot>((json) => Robot(
                  id: _parseToInt(json['id']),
                  position: (json['path'] as List<dynamic>)[0]
                      .map<int>(_parseToInt)
                      .toList(),
                  targetId: json['targetId'].toString(),
                  path: (json['path'] as List<dynamic>)
                      .map((p) => (p as List<dynamic>).map<int>(_parseToInt).toList())
                      .toList(),
                ))
            .toList();
        print('Mock robots: $robots');
        errorMessage = null;
      } else {
        final obstaclesList = jsonDecode(obstacles) as List;
        final targetsList = jsonDecode(targets) as List;
        final robotsList = jsonDecode(initialRobots) as List;
        final prompt = """
        Simulate $robotCount robots in a ${gridSize}x${gridSize} grid with obstacles at $obstaclesList and targets at $targetsList.
        Initial robot positions and target assignments are: $robotsList.
        For each robot:
        1. Assign the specified target from initialRobots.
        2. Compute a collision-free path with rewards: +10 (reaching target), -10 (collision with obstacle or robot), -1 per step.
        3. Use leaderless coordination with shared positions.
        Output: JSON array [{"id": robot_id, "path": [[x,y]], "targetId": target_id}].
        Example: [{"id": 1, "path": [[1,1],[1,2],[2,2]], "targetId": "T1"}, ...]
        Ensure valid JSON with no trailing text or explanations.
        """;
        print('Prompt sent: $prompt');
        final response = await _apiService.getSwarmResponse(prompt);
        print('Parsed API response: $response');
        if (response['choices'] == null || response['choices'].isEmpty) {
          throw Exception('No valid choices in API response');
        }
        final content = response['choices'][0]['message']['content'] as String;
        try {
          final data = jsonDecode(content) as List;
          robots = data
              .map<Robot>((json) => Robot(
                    id: _parseToInt(json['id']),
                    position: (json['path'] as List<dynamic>)[0]
                        .map<int>(_parseToInt)
                        .toList(),
                    targetId: json['targetId'].toString(),
                    path: (json['path'] as List<dynamic>)
                        .map((p) => (p as List<dynamic>).map<int>(_parseToInt).toList())
                        .toList(),
                  ))
              .toList();
          print('Converted robots: $robots');
          errorMessage = null;
        } catch (e) {
          final jsonMatch = RegExp(r'\[.*?\]', multiLine: true, dotAll: true).firstMatch(content);
          if (jsonMatch == null) {
            throw Exception('No valid JSON array found in response: $content');
          }
          final jsonString = jsonMatch.group(0)!;
          print('Extracted JSON string: $jsonString');
          final data = jsonDecode(jsonString) as List;
          robots = data
              .map<Robot>((json) => Robot(
                    id: _parseToInt(json['id']),
                    position: (json['path'] as List<dynamic>)[0]
                        .map<int>(_parseToInt)
                        .toList(),
                    targetId: json['targetId'].toString(),
                    path: (json['path'] as List<dynamic>)
                        .map((p) => (p as List<dynamic>).map<int>(_parseToInt).toList())
                        .toList(),
                  ))
              .toList();
          print('Converted robots: $robots');
          errorMessage = null;
        }
      }
    } catch (e) {
      print('Error details: $e');
      errorMessage = e.toString();
      if (e.toString().contains('402')) {
        print('402 Error: Add funds to OpenRouter account at https://openrouter.ai/billing.');
      }
      robots = [];
    }
    notifyListeners();
  }

  List<List<int>> _generateMockPath(
    int startX,
    int startY,
    int targetX,
    int targetY,
    List<dynamic> obstacles,
    List<List<int>> otherRobots,
    List<List<int>> otherTargets,
    int gridSize,
  ) {
    final path = [[startX, startY]];
    int currentX = startX;
    int currentY = startY;
    final visited = <String>{'$startX,$startY'};
    final maxSteps = gridSize * gridSize;
    int steps = 0;

    while (currentX != targetX || currentY != targetY) {
      if (steps >= maxSteps) {
        print('Max steps reached for [$startX,$startY] to [$targetX,$targetY]');
        break;
      }
      int nextX = currentX;
      int nextY = currentY;

      if (currentX != targetX) {
        nextX = currentX + (currentX < targetX ? 1 : -1);
      } else if (currentY != targetY) {
        nextY = currentY + (currentY < targetY ? 1 : -1);
      }

      bool isObstacle = obstacles.any((o) => o[0] == nextX && o[1] == nextY);
      bool isOtherRobot = otherRobots.any((r) => r[0] == nextX && r[1] == nextY);
      bool isOtherTarget = otherTargets.any((t) => t[0] == nextX && t[1] == nextY);
      bool isVisited = visited.contains('$nextX,$nextY');
      bool isOutOfBounds = nextX < 1 || nextX > gridSize || nextY < 1 || nextY > gridSize;

      if (!isObstacle && !isOtherRobot && !isOtherTarget && !isVisited && !isOutOfBounds) {
        path.add([nextX, nextY]);
        visited.add('$nextX,$nextY');
        currentX = nextX;
        currentY = nextY;
        steps++;
      } else {
        nextX = currentX;
        nextY = currentY + (currentY < targetY ? 1 : -1);
        isObstacle = obstacles.any((o) => o[0] == nextX && o[1] == nextY);
        isOtherRobot = otherRobots.any((r) => r[0] == nextX && r[1] == nextY);
        isOtherTarget = otherTargets.any((t) => t[0] == nextX && t[1] == nextY);
        isVisited = visited.contains('$nextX,$nextY');
        isOutOfBounds = nextY < 1 || nextY > gridSize;

        if (!isObstacle && !isOtherRobot && !isOtherTarget && !isVisited && !isOutOfBounds) {
          path.add([nextX, nextY]);
          visited.add('$nextX,$nextY');
          currentY = nextY;
          steps++;
        } else {
          nextX = currentX + (currentX < targetX ? -1 : 1);
          nextY = currentY;
          isObstacle = obstacles.any((o) => o[0] == nextX && o[1] == nextY);
          isOtherRobot = otherRobots.any((r) => r[0] == nextX && r[1] == nextY);
          isOtherTarget = otherTargets.any((t) => t[0] == nextX && t[1] == nextY);
          isVisited = visited.contains('$nextX,$nextY');
          isOutOfBounds = nextX < 1 || nextX > gridSize;

          if (!isObstacle && !isOtherRobot && !isOtherTarget && !isVisited && !isOutOfBounds) {
            path.add([nextX, nextY]);
            visited.add('$nextX,$nextY');
            currentX = nextX;
            steps++;
          } else {
            print('Path blocked for [$currentX,$currentY] to [$targetX,$targetY]');
            break;
          }
        }
      }
    }

    if (path.last[0] != targetX || path.last[1] != targetY) {
      path.add([targetX, targetY]);
      visited.add('$targetX,$targetY');
    }
    return path;
  }
}
