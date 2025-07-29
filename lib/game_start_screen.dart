import 'package:flutter/material.dart';
import 'defines.dart';
import 'game_provider.dart';
import 'package:provider/provider.dart';
import 'game_screen.dart';

class GameStartScreen extends StatefulWidget {
  const GameStartScreen({super.key});

  @override
  State<GameStartScreen> createState() => _GameStartScreenState();
}

class _GameStartScreenState extends State<GameStartScreen> {


  @override
  void initState() {
    super.initState();

    // Получаем настройки из провайдера
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    final teams = Provider.of<GameProvider>(context, listen: false).teams;
    if (settings.round == 1 && settings.startFlag) { // инициализируем только если 1 раунд
      settings.startFlag = false;
      for (TeamData team in teams) {
        for (String word in team.getAllWords()) {
          settings.words[word] = 1;
        }
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  String getRoundDescription(int round) {
    switch (round) {
      case 1:
        return 'Объясняй словами!';
      case 2:
        return 'Крокодил!';
      case 3:
        return 'Объясняй одним словом!';
      default:
        return 'Неизвестный раунд';
    }
  }

  void _startGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => GameScreen()),
    );
  }

  @override
Widget build(BuildContext context) {
  final settings = Provider.of<GameProvider>(context, listen: false).settings!;
  final gameProvider = Provider.of<GameProvider>(context, listen: false);

  final currentTeam = gameProvider.teams[settings.currentLeadingTeam];
  final currentPlayer = currentTeam.playersData.toList()[currentTeam.currentLeadingPlayer];

  return PopScope(
    canPop: false,
    child: Scaffold(
      appBar: AppBar(title: const Text("🔥 Игра Шляпа"), centerTitle: true, automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            Text(
              "Раунд ${settings.round}",
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.deepPurple[50],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  getRoundDescription(settings.round),
                  style: const TextStyle(fontSize: 20, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Card(
              color: Colors.lightBlue[50],
              margin: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Играет команда: ${currentTeam.teamName}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ведущий: ${currentPlayer.name}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _startGame,
                icon: const Icon(Icons.play_arrow),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Text('🚀 Начинаем!', style: TextStyle(fontSize: 20)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}
}