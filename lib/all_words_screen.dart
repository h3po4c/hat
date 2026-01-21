import 'package:flutter/material.dart';
import 'package:hat/game_start_screen.dart';
import 'package:provider/provider.dart';
import 'game_provider.dart';
import 'defines.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final GameSettings settings = gameProvider.settings!;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          children: [
            const Text(
              "Список всех слов игры:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: settings.words.length,
                itemBuilder: (context, index) {
                  final word = settings.words.keys.elementAt(index);
                  return Card(
                    child: ListTile(
                      title: Text(word, textAlign: TextAlign.center),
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
              icon: Icon(Icons.refresh, size: 28),
              label: Text('К следующему раунду'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GameStartScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
