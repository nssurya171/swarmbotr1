
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'viewmodels/swarm_viewmodel.dart';
import 'views/input_screen.dart';
import 'views/simulation_screen.dart';
import 'views/dashboard_screen.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');   

  runApp(
    MultiProvider(providers: [
         ChangeNotifierProvider(
      create: (context) => SwarmViewModel(), 
    ),
    ],
    child: const MyApp(),
    )
 
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SwarmBot Simulator',
      theme: ThemeData(
        primarySwatch: Colors.red,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.red,
          accentColor: Colors.orange,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Color(0xFF212121)),
          labelMedium: TextStyle(fontSize: 14, color: Color(0xFF212121)),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFEF5350), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red, width: 2),
          ),
          labelStyle: TextStyle(color: Color(0xFF212121)),
          alignLabelWithHint: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Color(0xFFEF5350),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ),
      initialRoute: '/input',
      routes: {
        '/input': (context) => const InputScreen(),
        '/simulation': (context) => SimulationScreen(
              gridSize: ModalRoute.of(context)?.settings.arguments != null
                  ? (ModalRoute.of(context)!.settings.arguments as Map)['gridSize'] ?? 5
                  : 6,
              robotCount: ModalRoute.of(context)?.settings.arguments != null
                  ? (ModalRoute.of(context)!.settings.arguments as Map)['robotCount'] ?? 3
                  : 4,
              obstacles: ModalRoute.of(context)?.settings.arguments != null
                  ? (ModalRoute.of(context)!.settings.arguments as Map)['obstacles'] ?? []
                  : [],
              targets: ModalRoute.of(context)?.settings.arguments != null
                  ? (ModalRoute.of(context)!.settings.arguments as Map)['targets'] ?? []
                  : [],
              initialRobots: ModalRoute.of(context)?.settings.arguments != null
                  ? (ModalRoute.of(context)!.settings.arguments as Map)['initialRobots'] ?? []
                  : [],
            ),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}

