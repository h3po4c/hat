import 'package:flutter/material.dart';
import 'package:hat/game_start_screen.dart';
import 'package:provider/provider.dart';
import 'game_provider.dart';
import 'statistics_screen.dart';

class CountScoreScreen extends StatefulWidget {
  final Map<String, bool> playedWords;

  const CountScoreScreen({super.key, required this.playedWords});

  @override
  State<CountScoreScreen> createState() => _CountScoreScreenState();
}

class _CountScoreScreenState extends State<CountScoreScreen> {
  late Map<String, bool> wordsMap;

  @override
  void initState() {
    super.initState();
    wordsMap = Map<String, bool>.from(widget.playedWords);
  }

  @override
  Widget build(BuildContext context) {
    final keys = wordsMap.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Проверка слов")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: keys.length,
              itemBuilder: (context, index) {
                final word = keys[index];
                final guessed = wordsMap[word] ?? false;
                return ListTile(
                  title: Text(word),
                  trailing: Switch(
                    value: guessed,
                    onChanged: (value) {
                      setState(() {
                        wordsMap[word] = value;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              int guessedWordsCount = 0;
              final gameProvider = Provider.of<GameProvider>(context, listen: false);
              for (var entry in wordsMap.entries) {
                if (entry.value) {
                  gameProvider.settings!.words[entry.key] =
                      (gameProvider.settings!.words[entry.key] ?? 0) + 1;
                  guessedWordsCount++;
                }
              }
              gameProvider.teams[gameProvider.settings!.currentLeadingTeam].score += guessedWordsCount;
              gameProvider.teams[gameProvider.settings!.currentLeadingTeam].currentLeadingPlayer = (gameProvider.teams[gameProvider.settings!.currentLeadingTeam].currentLeadingPlayer + 1) % gameProvider.teams[gameProvider.settings!.currentLeadingTeam].playersData.length;
              gameProvider.settings!.currentLeadingTeam = (gameProvider.settings!.currentLeadingTeam + 1) % gameProvider.settings!.numberOfTeams;
              List<String> wordsInNextRound =  gameProvider.settings!.words.keys
                                                .where((word) => (gameProvider.settings!.words[word] ?? 0) == gameProvider.settings!.round)
                                                .toList();
              if (wordsInNextRound.isEmpty) {
                gameProvider.settings!.round++;
                Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatisticsScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GameStartScreen()),
                );
              }
            },
            child: const Text('Подтвердить'),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}
