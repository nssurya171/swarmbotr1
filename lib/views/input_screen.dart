

import 'package:flutter/material.dart';
import 'dart:convert';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  _InputScreenState createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> with TickerProviderStateMixin {
  final _gridSizeController = TextEditingController(text: '5');
  final _robotCountController = TextEditingController(text: '3');
  final List<Map<String, TextEditingController>> _obstacleControllers = [
    {'x': TextEditingController(text: '2'), 'y': TextEditingController(text: '2')},
    {'x': TextEditingController(text: '3'), 'y': TextEditingController(text: '3')},
  ];
  final List<Map<String, TextEditingController>> _targetControllers = [
    {'x': TextEditingController(text: '1'), 'y': TextEditingController(text: '4'), 'id': TextEditingController(text: 'T1')},
    {'x': TextEditingController(text: '4'), 'y': TextEditingController(text: '1'), 'id': TextEditingController(text: 'T2')},
    {'x': TextEditingController(text: '5'), 'y': TextEditingController(text: '5'), 'id': TextEditingController(text: 'T3')},
  ];
  final List<Map<String, TextEditingController>> _robotControllers = [
    {'x': TextEditingController(text: '1'), 'y': TextEditingController(text: '1'), 'id': TextEditingController(text: 'R1'), 'targetId': TextEditingController(text: 'T3')},
    {'x': TextEditingController(text: '1'), 'y': TextEditingController(text: '5'), 'id': TextEditingController(text: 'R2'), 'targetId': TextEditingController(text: 'T1')},
    {'x': TextEditingController(text: '5'), 'y': TextEditingController(text: '1'), 'id': TextEditingController(text: 'R3'), 'targetId': TextEditingController(text: 'T2')},
  ];
  bool _isObstaclesEditingEnabled = false;
  bool _isTargetsEditingEnabled = false;
  bool _isRobotsEditingEnabled = false;
  late AnimationController _gridCardController;
  late AnimationController _obstacleCardController;
  late AnimationController _targetCardController;
  late AnimationController _robotCardController;
  late Animation<Offset> _gridCardAnimation;
  late Animation<Offset> _obstacleCardAnimation;
  late Animation<Offset> _targetCardAnimation;
  late Animation<Offset> _robotCardAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize animation controllers
    _gridCardController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _obstacleCardController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _targetCardController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _robotCardController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    // Initialize slide animations
    _gridCardAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _gridCardController, curve: Curves.easeOut),
    );
    _obstacleCardAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _obstacleCardController, curve: Curves.easeOut),
    );
    _targetCardAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _targetCardController, curve: Curves.easeOut),
    );
    _robotCardAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _robotCardController, curve: Curves.easeOut),
    );
    // Start animations
    _gridCardController.forward();
    _obstacleCardController.forward();
    _targetCardController.forward();
    _robotCardController.forward();
    // Set up controller listeners
    _gridSizeController.addListener(() => setState(() {}));
    _robotCountController.addListener(() => setState(() {}));
    for (var controller in _obstacleControllers) {
      controller['x']?.addListener(() => setState(() {}));
      controller['y']?.addListener(() => setState(() {}));
    }
    for (var controller in _targetControllers) {
      controller['x']?.addListener(() => setState(() {}));
      controller['y']?.addListener(() => setState(() {}));
      controller['id']?.addListener(() => setState(() {}));
    }
    for (var controller in _robotControllers) {
      controller['x']?.addListener(() => setState(() {}));
      controller['y']?.addListener(() => setState(() {}));
      controller['id']?.addListener(() => setState(() {}));
      controller['targetId']?.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _gridCardController.dispose();
    _obstacleCardController.dispose();
    _targetCardController.dispose();
    _robotCardController.dispose();
    _gridSizeController.dispose();
    _robotCountController.dispose();
    for (var controller in _obstacleControllers) {
      controller['x']?.dispose();
      controller['y']?.dispose();
    }
    for (var controller in _targetControllers) {
      controller['x']?.dispose();
      controller['y']?.dispose();
      controller['id']?.dispose();
    }
    for (var controller in _robotControllers) {
      controller['x']?.dispose();
      controller['y']?.dispose();
      controller['id']?.dispose();
      controller['targetId']?.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> validateAndParseInputs(int gridSize, int robotCount, {bool forSimulation = false}) {
    final obstacles = _obstacleControllers.map((c) {
      final x = int.tryParse(c['x']!.text);
      final y = int.tryParse(c['y']!.text);
      if (forSimulation && (x == null || y == null)) {
        throw 'Invalid obstacle coordinates: ${c['x']!.text},${c['y']!.text}';
      }
      return [x ?? 1, y ?? 1];
    }).toList();
    final targets = _targetControllers.map((c) {
      final x = int.tryParse(c['x']!.text);
      final y = int.tryParse(c['y']!.text);
      if (forSimulation && (x == null || y == null)) {
        throw 'Invalid target coordinates: ${c['x']!.text},${c['y']!.text}';
      }
      return [x ?? 1, y ?? 1, c['id']!.text.isEmpty ? 'T${_targetControllers.indexOf(c) + 1}' : c['id']!.text];
    }).toList();
    final initialRobots = _robotControllers.map((c) {
      final x = int.tryParse(c['x']!.text);
      final y = int.tryParse(c['y']!.text);
      if (forSimulation && (x == null || y == null)) {
        throw 'Invalid robot coordinates: ${c['x']!.text},${c['y']!.text}';
      }
      return [
        x ?? 1,
        y ?? 1,
        c['id']!.text.isEmpty ? 'R${_robotControllers.indexOf(c) + 1}' : c['id']!.text,
        c['targetId']!.text.isEmpty ? 'T1' : c['targetId']!.text,
      ];
    }).toList();

    if (forSimulation) {
      if (gridSize < 1) throw 'Grid size must be positive';
      if (robotCount < 1 || robotCount != initialRobots.length) throw 'Robot count mismatch';
      if (targets.length != robotCount) throw 'Target count must match robot count';
      final positions = <List<int>>[
        ...obstacles,
        ...targets.map((t) => [t[0] as int, t[1] as int]),
        ...initialRobots.map((r) => [r[0] as int, r[1] as int]),
      ];
      for (var pos in positions) {
        if (pos[0] < 1 || pos[0] > gridSize || pos[1] < 1 || pos[1] > gridSize) {
          throw 'Coordinates out of grid bounds: ${pos[0]},${pos[1]}';
        }
      }
      final posSet = positions.map((p) => '${p[0]},${p[1]}').toSet();
      if (posSet.length != positions.length) throw 'Overlapping positions detected';
      final targetIds = targets.map((t) => (t[2] as String).toLowerCase()).toSet();
      for (var robot in initialRobots) {
        if (!targetIds.contains((robot[3] as String).toLowerCase())) {
          throw 'Invalid target ID for robot ${robot[2]}: ${robot[3]}';
        }
      }
      final targetIdList = targets.map((t) => (t[2] as String).toLowerCase()).toList();
      if (targetIdList.length != targetIdList.toSet().length) {
        throw 'Duplicate target ID detected';
      }
      final robotIdList = initialRobots.map((r) => (r[2] as String).toLowerCase()).toList();
      if (robotIdList.length != robotIdList.toSet().length) {
        throw 'Duplicate robot ID detected';
      }
    }

    return {
      'obstacles': jsonEncode(obstacles),
      'targets': jsonEncode(targets),
      'initialRobots': jsonEncode(initialRobots),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'SwarmBot Design',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFEF5350),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE0B2), Color(0xFFFFEBEE)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SlideTransition(
                position: _gridCardAnimation,
                child: Card(
                  elevation: 4,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8, top: 8),
                          child: Text(
                            'Grid Design Pattern',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF212121)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Grid Size: ${_gridSizeController.text}',
                          style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
                        ),
                        Slider(
                          value: double.tryParse(_gridSizeController.text) ?? 5,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: _gridSizeController.text,
                          activeColor: const Color(0xFFEF5350),
                          onChanged: (value) {
                            setState(() {
                              _gridSizeController.text = value.round().toString();
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Robot Count: ${_robotCountController.text}',
                          style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
                        ),
                        Slider(
                          value: double.tryParse(_robotCountController.text) ?? 3,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: _robotCountController.text,
                          activeColor: const Color(0xFFEF5350),
                          onChanged: (value) {
                            setState(() {
                              _robotCountController.text = value.round().toString();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SlideTransition(
                position: _obstacleCardAnimation,
                child: Card(
                  elevation: 4,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8, top: 8),
                          child: Text(
                            'Obstacles',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF212121)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            _isObstaclesEditingEnabled ? 'Editing obstacles enabled' : 'Tap Edit to modify obstacles',
                            style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isObstaclesEditingEnabled = !_isObstaclesEditingEnabled;
                              });
                            },
                            child: Text(_isObstaclesEditingEnabled ? 'Done' : 'Edit'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._obstacleControllers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final controller = entry.value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['x'],
                                    enabled: _isObstaclesEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Obstacle ${index + 1} X',
                                      errorText: _isObstaclesEditingEnabled &&
                                              int.tryParse(controller['x']!.text) == null &&
                                              controller['x']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['y'],
                                    enabled: _isObstaclesEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Obstacle ${index + 1} Y',
                                      errorText: _isObstaclesEditingEnabled &&
                                              int.tryParse(controller['y']!.text) == null &&
                                              controller['y']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                SizedBox(
                                  width: 48,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: _isObstaclesEditingEnabled
                                        ? () {
                                            setState(() {
                                              controller['x']?.dispose();
                                              controller['y']?.dispose();
                                              _obstacleControllers.removeAt(index);
                                            });
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _isObstaclesEditingEnabled
                                ? () {
                                    setState(() {
                                      final newController = {
                                        'x': TextEditingController(),
                                        'y': TextEditingController(),
                                      };
                                      newController['x']?.addListener(() => setState(() {}));
                                      newController['y']?.addListener(() => setState(() {}));
                                      _obstacleControllers.add(newController);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Obstacle'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SlideTransition(
                position: _targetCardAnimation,
                child: Card(
                  elevation: 4,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8, top: 8),
                          child: Text(
                            'Targets',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF212121)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            _isTargetsEditingEnabled ? 'Editing targets enabled' : 'Tap Edit to modify targets',
                            style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isTargetsEditingEnabled = !_isTargetsEditingEnabled;
                              });
                            },
                            child: Text(_isTargetsEditingEnabled ? 'Done' : 'Edit'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._targetControllers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final controller = entry.value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['x'],
                                    enabled: _isTargetsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Target ${index + 1} X',
                                      errorText: _isTargetsEditingEnabled &&
                                              int.tryParse(controller['x']!.text) == null &&
                                              controller['x']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['y'],
                                    enabled: _isTargetsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Target ${index + 1} Y',
                                      errorText: _isTargetsEditingEnabled &&
                                              int.tryParse(controller['y']!.text) == null &&
                                              controller['y']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['id'],
                                    enabled: _isTargetsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Target ${index + 1} ID',
                                      errorText: _isTargetsEditingEnabled && controller['id']!.text.isEmpty
                                          ? 'Enter an ID'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 48,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: _isTargetsEditingEnabled
                                        ? () {
                                            setState(() {
                                              controller['x']?.dispose();
                                              controller['y']?.dispose();
                                              controller['id']?.dispose();
                                              _targetControllers.removeAt(index);
                                            });
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _isTargetsEditingEnabled
                                ? () {
                                    setState(() {
                                      final newController = {
                                        'x': TextEditingController(),
                                        'y': TextEditingController(),
                                        'id': TextEditingController(text: 'T${_targetControllers.length + 1}'),
                                      };
                                      newController['x']?.addListener(() => setState(() {}));
                                      newController['y']?.addListener(() => setState(() {}));
                                      newController['id']?.addListener(() => setState(() {}));
                                      _targetControllers.add(newController);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Target'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SlideTransition(
                position: _robotCardAnimation,
                child: Card(
                  elevation: 4,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 8, top: 8),
                          child: Text(
                            'Robots',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF212121)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            _isRobotsEditingEnabled ? 'Editing robots enabled' : 'Tap Edit to modify robots',
                            style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _isRobotsEditingEnabled = !_isRobotsEditingEnabled;
                              });
                            },
                            child: Text(_isRobotsEditingEnabled ? 'Done' : 'Edit'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ..._robotControllers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final controller = entry.value;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['x'],
                                    enabled: _isRobotsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Robot ${index + 1} X',
                                      errorText: _isRobotsEditingEnabled &&
                                              int.tryParse(controller['x']!.text) == null &&
                                              controller['x']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['y'],
                                    enabled: _isRobotsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Robot ${index + 1} Y',
                                      errorText: _isRobotsEditingEnabled &&
                                              int.tryParse(controller['y']!.text) == null &&
                                              controller['y']!.text.isNotEmpty
                                          ? 'Enter a number'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: controller['id'],
                                    enabled: _isRobotsEditingEnabled,
                                    decoration: InputDecoration(
                                      labelText: 'Robot ${index + 1} ID',
                                      errorText: _isRobotsEditingEnabled && controller['id']!.text.isEmpty
                                          ? 'Enter an ID'
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: DropdownButtonFormField<String>(
                                    value: controller['targetId']!.text.isEmpty ? null : controller['targetId']!.text,
                                    decoration: InputDecoration(
                                      labelText: 'Robot ${index + 1} Target ID',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      errorText: _isRobotsEditingEnabled && controller['targetId']!.text.isEmpty
                                          ? 'Select a Target ID'
                                          : null,
                                    ),
                                    items: _targetControllers
                                        .map((t) => DropdownMenuItem<String>(
                                              value: t['id']!.text,
                                              child: Text(t['id']!.text),
                                            ))
                                        .toList(),
                                    onChanged: _isRobotsEditingEnabled
                                        ? (value) {
                                            setState(() {
                                              controller['targetId']!.text = value ?? '';
                                            });
                                          }
                                        : null,
                                  ),
                                ),
                                SizedBox(
                                  width: 18,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: _isRobotsEditingEnabled
                                        ? () {
                                            setState(() {
                                              controller['x']?.dispose();
                                              controller['y']?.dispose();
                                              controller['id']?.dispose();
                                              controller['targetId']?.dispose();
                                              _robotControllers.removeAt(index);
                                            });
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _isRobotsEditingEnabled
                                ? () {
                                    setState(() {
                                      final newController = {
                                        'x': TextEditingController(),
                                        'y': TextEditingController(),
                                        'id': TextEditingController(text: 'R${_robotControllers.length + 1}'),
                                        'targetId': TextEditingController(),
                                      };
                                      newController['x']?.addListener(() => setState(() {}));
                                      newController['y']?.addListener(() => setState(() {}));
                                      newController['id']?.addListener(() => setState(() {}));
                                      newController['targetId']?.addListener(() => setState(() {}));
                                      _robotControllers.add(newController);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Robot'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      try {
                        final gridSize = int.tryParse(_gridSizeController.text) ?? 5;
                        final robotCount = int.tryParse(_robotCountController.text) ?? 3;
                        final parsed = validateAndParseInputs(gridSize, robotCount, forSimulation: true);
                        Navigator.pushNamed(
                          context,
                          '/simulation',
                          arguments: {
                            'gridSize': gridSize,
                            'robotCount': robotCount,
                            'obstacles': parsed['obstacles'] as String,
                            'targets': parsed['targets'] as String,
                            'initialRobots': parsed['initialRobots'] as String,
                          },
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Invalid input: $e'),
                            duration: const Duration(seconds: 5),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Proceed to Simulation'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}