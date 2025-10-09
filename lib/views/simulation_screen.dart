

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/swarm_viewmodel.dart';
import '../widgets/grid_painter.dart';


class SimulationScreen extends StatefulWidget {
  final int gridSize;
  final int robotCount;
  final String obstacles;
  final String targets;
  final String initialRobots;

  const SimulationScreen({
    super.key,
    required this.gridSize,
    required this.robotCount,
    required this.obstacles,
    required this.targets,
    required this.initialRobots,
  });

  @override
  _SimulationScreenState createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  bool _isRunning = false;
  bool _useMockResponse = true;
  

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void runSimulation() async {
    if (!_useMockResponse && Provider.of<SwarmViewModel>(context, listen: false).apiService.openRouterApiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set OpenRouter API key')),
      );
      return;
    }
    setState(() {
      _isRunning = true;
    });
    final viewModel = Provider.of<SwarmViewModel>(context, listen: false);
    viewModel.reset();
    await viewModel.runSimulation(
      gridSize: widget.gridSize,
      robotCount: widget.robotCount,
      obstacles: widget.obstacles,
      targets: widget.targets,
      initialRobots: widget.initialRobots,
      useMockResponse: _useMockResponse,
    );
    if (viewModel.robots.isEmpty && viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage!)),
      );
    } else {
      print('Starting animation for ${viewModel.robots.length} robots');
      _controller.forward(from: 0.0);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Simulation completed')),
          );
        }
      });
    }
    setState(() {
      _isRunning = false;
    });
  }

  void resetSimulation() {
    _controller.reset();
    Provider.of<SwarmViewModel>(context, listen: false).reset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Simulation reset')),
    );
    setState(() {});
  }

 @override
Widget build(BuildContext context) {
  final viewModel = Provider.of<SwarmViewModel>(context);
  final cellSize = 384.0 / widget.gridSize;
  final gridSizePx = cellSize * widget.gridSize;
  final constraints = BoxConstraints(maxWidth: 400.0, maxHeight: 400.0);

  return Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: const Text('SwarmBot Simulation',
      style: TextStyle(color: Colors.white),),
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
  child: Stack(
    children: [
    
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400.0, maxHeight: 400.0),
          child: CustomPaint(
            size: Size(gridSizePx, gridSizePx),
            painter: GridPainter(
              gridSize: widget.gridSize,
              cellSize: cellSize,
              obstacles: widget.obstacles,
              targets: widget.targets,
              initialRobots: widget.initialRobots,
              robots: viewModel.robots,
              animationValue: _controller.value,
              useMockResponse: _useMockResponse,
            ),
          ),
        ),
      ),

      
      if (_isRunning)
        const Center(child: CircularProgressIndicator()),

  
      Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mock API',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _useMockResponse ? const Color(0xFFEF5350) : Colors.white,
                ),
              ),
              Switch(
                value: _useMockResponse,
                activeColor: const Color(0xFFEF5350) ,
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.white70,
                onChanged: (value) {
                  setState(() {
                    _useMockResponse = value;
                  });
                },
              ),
              Text(
                'Real API',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: !_useMockResponse ? const Color(0xFFEF5350)  : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
),

    floatingActionButton: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FloatingActionButton(
          heroTag: "run_simluation",
          onPressed: _isRunning ? null : runSimulation,
          backgroundColor: _isRunning ? Colors.grey : Colors.green,
          child: const Icon(Icons.play_arrow),
        ),
        const SizedBox(width: 10),
        FloatingActionButton(
          heroTag: 'reset_simulation',
          onPressed: resetSimulation,
          backgroundColor: Colors.blue,
          child: const Icon(Icons.refresh),
        ),
        const SizedBox(width: 10),
        FloatingActionButton(
          heroTag: 'dashboard_page',
          onPressed: () {
            Navigator.pushNamed(context, '/dashboard');
          },
          backgroundColor: Colors.orange,
          child: const Icon(Icons.analytics),
        ),
      ],
    ),
  );
}
}
