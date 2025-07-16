import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_provider.dart';
import 'defines.dart';
import 'count_score_screen.dart';

class GameScreen extends StatefulWidget {

  const GameScreen({
    super.key
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int currentIndex = 0;
  late final ValueNotifier<int> _timerNotifier;
  late final ValueNotifier<bool> _isRunning;
  late final ValueNotifier<bool> _isFinished;
  late int timerSeconds;
  List<String> currentWords = [];
  Map<String, bool> playedWords = {};
  late int currentScore;
  late String currentWord;

  @override
  void initState() {
    super.initState();
    GameSettings settings = Provider.of<GameProvider>(context, listen: false).settings!;
    int roundTimer = settings.round == 1
        ? settings.timer1round
        : settings.round == 2
            ? settings.timer2round
            : settings.timer3round;
    timerSeconds = roundTimer;
    _timerNotifier = ValueNotifier(timerSeconds);
    _isRunning = ValueNotifier(true);
    _isFinished = ValueNotifier(false);
    currentWords = settings.words.keys
        .where((word) => (settings.words[word] ?? 0) == settings.round)
        .toList();
    currentWords.shuffle();
    currentScore = 0;
    currentIndex = 0;
    currentWord = currentWords.isNotEmpty ? currentWords[currentIndex] : '';
    playedWords[currentWord] = false;
    startTimer();
  }

  void startTimer() async {
    _isRunning.value = true;
    _isFinished.value = false;
    _timerNotifier.value = timerSeconds;
    while (_timerNotifier.value > 0 && _isRunning.value) {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isRunning.value) break;
      _timerNotifier.value--;
    }
    if (_timerNotifier.value == 0) {
      _isFinished.value = true;
        Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => CountScoreScreen(playedWords: playedWords)),
      );
    }
  }

  void nextWord({bool guessed = false}) {
    if (guessed) {
      playedWords[currentWord] = true;
      currentScore++;
    }
    if (currentIndex < currentWords.length - 1) {
      setState(() {
        currentIndex++;
        currentWord = currentWords[currentIndex];
        playedWords[currentWord] = false;
      });
    } else {
      _isRunning.value = false;
      Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => CountScoreScreen(playedWords: playedWords)),
    );
    }
  }

  @override
  void dispose() {
    _isRunning.value = false;
    _timerNotifier.dispose();
    _isRunning.dispose();
    _isFinished.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('РАБОТАЕМ БРАТЬЯ!'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentWord,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ValueListenableBuilder<int>(
              valueListenable: _timerNotifier,
              builder: (context, value, child) {
                return Text(
                  'Осталось времени: $value сек',
                  style: const TextStyle(fontSize: 24, color: Colors.red),
                );
              },
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isFinished.value ? null : () => nextWord(guessed: true),
              child: const Text('Угадано'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _isFinished.value ? null : () => nextWord(),
              child: const Text('Пропустить'),
            ),
          ],
        ),
      ),
    );
  }
}
