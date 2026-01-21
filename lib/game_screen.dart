import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_provider.dart';
import 'defines.dart';
import 'count_score_screen.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  late final ValueNotifier<int> _timerNotifier;
  late final ValueNotifier<bool> _isRunning;
  late final ValueNotifier<bool> _isFinished;
  late final SkipSetting _skipConfig;
  late bool _showSkipButton;
  late int timerSeconds;
  List<String> currentWords = [];
  Map<String, bool> playedWords = {};
  late int currentScore;
  late String currentWord;
  late final AudioPlayer _audioPlayer;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    GameSettings settings = Provider.of<GameProvider>(
      context,
      listen: false,
    ).settings!;
    int roundTimer = settings.round == 1
        ? settings.timer1round
        : settings.round == 2
        ? settings.timer2round
        : settings.timer3round;
    timerSeconds = roundTimer;
    _timerNotifier = ValueNotifier(timerSeconds);
    _isRunning = ValueNotifier(true);
    _isFinished = ValueNotifier(false);
    _skipConfig = settings.skipConfig;
    currentWords = settings.words.keys
        .where((word) => (settings.words[word] ?? 0) == settings.round)
        .toList();
    currentWords.shuffle();
    currentScore = 0;
    currentIndex = 0;
    currentWord = currentWords.isNotEmpty ? currentWords[currentIndex] : '';
    playedWords[currentWord] = false;
    _showSkipButton = settings.skipConfig == SkipSetting.disabled ? false : true;

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeController.forward();
    _audioPlayer = AudioPlayer();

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

      if (_timerNotifier.value <= 3 && _timerNotifier.value > 0) {
        _playTickSound();
      }
    }

    if (_timerNotifier.value == 0) {
      _isFinished.value = true;
      _isFinished.value = true;
      await _executeEndSequence();
      // delay before switching to next screen
      await Future.delayed(const Duration(milliseconds: 2000));

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CountScoreScreen(playedWords: playedWords),
          ),
        );
      }
    }
  }

  Future<void> _executeEndSequence() async {
    await _audioPlayer.play(AssetSource('sounds/round_end.mp3'));
    await HapticFeedback.heavyImpact();
  }

  void _playTickSound() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.vibrate();
  }

  void nextWord({bool guessed = false}) {
    if (guessed) {
      playedWords[currentWord] = true;
      currentScore++;
    } else {
     if (_skipConfig == SkipSetting.oneSkip) {
        _showSkipButton = false;
      }
    }
    if (currentIndex < currentWords.length - 1) {
      setState(() {
        currentIndex++;
        currentWord = currentWords[currentIndex];
        playedWords[currentWord] = false;
        _fadeController.forward(from: 0);
      });
    } else {
      _isRunning.value = false;
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CountScoreScreen(playedWords: playedWords),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _isRunning.value = false;
    _timerNotifier.dispose();
    _isRunning.dispose();
    _isFinished.dispose();
    _fadeController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Color _timerColor(int secondsLeft) {
    if (secondsLeft > timerSeconds * 0.6) return Colors.green.shade700;
    if (secondsLeft > timerSeconds * 0.3) return Colors.orange.shade700;
    return Colors.red.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF0F4FF), Color(0xFFD9E2FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _fadeController,
                  child: SizedBox(
                    height: 80,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        currentWord,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: Colors.blueGrey.shade900,
                          shadows: const [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 6,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                // Time counter
                ValueListenableBuilder<int>(
                  valueListenable: _timerNotifier,
                  builder: (context, value, child) {
                    return Text(
                      '$value',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: _timerColor(value),
                        shadows: const [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 3,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 50),
                // Solved button
                ValueListenableBuilder<bool>(
                  valueListenable: _isFinished,
                  builder: (context, isFinished, child) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 25,
                          horizontal: 90,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        backgroundColor: isFinished
                            ? Colors.grey.shade400
                            : Colors.deepPurpleAccent,
                        elevation: 8,
                        shadowColor: Colors.black38,
                      ),
                      onPressed: isFinished
                          ? null
                          : () => nextWord(guessed: true),
                      child: const Text(
                        'Угадано',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
                // Skip button
                  ValueListenableBuilder<bool>(
                    valueListenable: _isFinished,
                    builder: (context, isFinished, child) {
                      return TextButton(
                        onPressed: _showSkipButton ? () => nextWord() : null,
                        child: Text(
                          'Пропустить',
                          style: TextStyle(
                            fontSize: 18,
                            color: _showSkipButton
                                ? Colors.indigo.shade700
                                : Colors.grey.shade400,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
