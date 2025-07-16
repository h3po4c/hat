import 'package:flutter/material.dart';
import 'package:hat/game_start_screen.dart';
import 'defines.dart';
import 'game_provider.dart';
import 'package:provider/provider.dart';
import 'give_to_another.dart';

class InputWordsScreen extends StatefulWidget {
  const InputWordsScreen({super.key});

  @override
  State<InputWordsScreen> createState() => _InputWordsScreenState();
}

class _InputWordsScreenState extends State<InputWordsScreen> {
  late List<TextEditingController> _wordControllers;
  final TextEditingController _nameController = TextEditingController(text: 'Имя');
  late int wordsCount;
  int? _selectedTeam;

  @override
  void initState() {
    super.initState();

    // Получаем настройки из провайдера
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    wordsCount = settings.numberOfWordsPerPlayer;

    _wordControllers = List.generate(wordsCount, (word) => TextEditingController(text: 'слово $word'));
  }

  @override
  void dispose() {
    for (var controller in _wordControllers) {
      controller.dispose();
    }
    _nameController.dispose();
    super.dispose();
  }

  void _submitWords() {
    final currPlayer = Provider.of<GameProvider>(context, listen: false).currentPlayer;
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    List<String> words = _wordControllers.map((c) => c.text).toList();
    String playerName = _nameController.text;

    final player = PlayerData(
      id: currPlayer,
      name: playerName,
      words: words,
      attr: 0,
    );

    if (_selectedTeam != null) {
      Provider.of<GameProvider>(context, listen: false).teams[_selectedTeam!].addPlayer(player);
    }

    if (currPlayer < settings.numberOfPlayers - 1) {
      setState(() {
        Provider.of<GameProvider>(context, listen: false).currentPlayer++;
        // очищаем текстовые поля
        for (var controller in _wordControllers) {
          controller.clear();
        }
        _nameController.clear();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => GiveToAnotherPlayerScreen()),
        );
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GameStartScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    final teams = Provider.of<GameProvider>(context, listen: false).teams;
    return Scaffold(
      appBar: AppBar(title: Text("Игрок ${Provider.of<GameProvider>(context, listen: false).currentPlayer + 1} — ввод слов")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Имя игрока",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            ..._wordControllers.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: TextField(
                  controller: entry.value,
                  decoration: InputDecoration(
                    labelText: "Слово ${entry.key + 1}",
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButton<int>(
              value: _selectedTeam,
              hint: const Text("Выберите команду"),
              isExpanded: true,
              items: List.generate(settings.numberOfTeams, (index) {
                return DropdownMenuItem(
                  value: index,
                  child: Text('Команда ${teams[index].teamName}'),
                );
              }),
              onChanged: (value) {
                setState(() {
                  _selectedTeam = value;
                });
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitWords,
              child: const Text('Сохранить'),
            )
          ],
        ),
      ),
    );
  }
}
