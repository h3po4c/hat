import 'package:flutter/material.dart';
import 'package:hat/game_start_screen.dart';
import 'package:provider/provider.dart';
import 'game_provider.dart';
import 'defines.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  String titleString(GameProvider provider){
    if (provider.settings!.round != 4) {
      return "Итоги раунда ${provider.settings!.round - 1}";
    } else {
      return "Итоги игры";
    }
  }

  String buttonString(GameProvider provider){
    if (provider.settings!.round != 4) {
      return "Следующий раунд";
    } else {
      return "В главное меню";
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final List<TeamData> teams = List.from(gameProvider.teams);

    // Сортируем по убыванию очков
    teams.sort((a, b) => b.score.compareTo(a.score));

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: Text(titleString(gameProvider)),automaticallyImplyLeading: false),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                "🏆 Победитель",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Card(
                color: Colors.amber[100],
                child: ListTile(
                  title: Text(
                    teams.first.teamName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    "очков: ${teams.first.score}",
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "🥈 Остальные команды",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: teams.length - 1,
                  itemBuilder: (context, index) {
                    final team = teams[index + 1];
                    return Card(
                      child: ListTile(
                        title: Text(team.teamName),
                        trailing: Text("очков: ${team.score}"),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 6,
                  shadowColor: Colors.deepPurpleAccent,
                ),
                icon: Icon(
                  gameProvider.settings!.round == 4 ? Icons.home : Icons.refresh,
                  size: 28,
                ),
                label: Text(buttonString(gameProvider)),
                onPressed: () {
                  if (gameProvider.settings!.round == 4) {
                    gameProvider.clearAll();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const GameStartScreen()),
                    );
                  }
                },
              ),
              const SizedBox(height: 40),
            ],
            
          ),
        ),
      ),
    );
  }
}