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
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Проверка слов"),
          automaticallyImplyLeading: false,
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 1,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: keys.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final word = keys[index];
                    final guessed = wordsMap[word] ?? false;
                    return ListTile(
                      title: Text(word, style: const TextStyle(fontSize: 18)),
                      trailing: Switch.adaptive(
                        value: guessed,
                        activeColor: theme.colorScheme.primary,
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    int guessedWordsCount = 0;
                    final gameProvider = Provider.of<GameProvider>(
                      context,
                      listen: false,
                    );
                    for (var entry in wordsMap.entries) {
                      if (entry.value) {
                        gameProvider.settings!.words[entry.key] =
                            (gameProvider.settings!.words[entry.key] ?? 0) + 1;
                        guessedWordsCount++;
                      }
                    }
                    gameProvider
                            .teams[gameProvider.settings!.currentLeadingTeam]
                            .score +=
                        guessedWordsCount;
                    gameProvider
                            .teams[gameProvider.settings!.currentLeadingTeam]
                            .currentLeadingPlayer =
                        (gameProvider
                                .teams[gameProvider
                                    .settings!
                                    .currentLeadingTeam]
                                .currentLeadingPlayer +
                            1) %
                        gameProvider
                            .teams[gameProvider.settings!.currentLeadingTeam]
                            .playersData
                            .length;
                    gameProvider.settings!.currentLeadingTeam =
                        (gameProvider.settings!.currentLeadingTeam + 1) %
                        gameProvider.settings!.numberOfTeams;
                    List<String> wordsInNextRound = gameProvider
                        .settings!
                        .words
                        .keys
                        .where(
                          (word) =>
                              (gameProvider.settings!.words[word] ?? 0) ==
                              gameProvider.settings!.round,
                        )
                        .toList();
                    if (wordsInNextRound.isEmpty) {
                      gameProvider.settings!.round++;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StatisticsScreen(),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GameStartScreen(),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 32,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 6,
                    shadowColor: Colors.deepPurpleAccent,
                  ),
                  child: const Text(
                    'Подтвердить',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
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
