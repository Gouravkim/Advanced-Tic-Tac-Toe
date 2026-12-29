import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/sound_manager.dart';

// ⚠️ CRITICAL: You MUST import your GameStateService here! 
// Uncomment the line below and adjust the path to match your actual file location:
import 'services/game_state_service.dart'; // <-- CHANGE THIS PATH IF NEEDED

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // 1. Initialize Sound Manager (Singleton)
  await SoundManager.instance.initialize();
  await SoundManager.instance.playBackgroundMusic();

  runApp(
    // 2. Provide GameStateService so home_screen.dart can find it
    ChangeNotifierProvider(
      create: (_) => GameStateService(), // <-- Ensure this matches your original service class name
      child: const AdvancedTicTacToeApp(),
    ),
  );
}

class AdvancedTicTacToeApp extends StatelessWidget {
  const AdvancedTicTacToeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Tic-Tac-Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}