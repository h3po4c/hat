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
  final TextEditingController _nameController = TextEditingController(text: '');
  late int wordsCount;
  int? _selectedTeam;

  @override
  void initState() {
    super.initState();

    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    wordsCount = settings.numberOfWordsPerPlayer;

    _wordControllers = List.generate(wordsCount, (index) => TextEditingController());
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
    List<String> words = _wordControllers.map((c) => c.text.trim()).where((w) => w.isNotEmpty).toList();
    String playerName = _nameController.text.trim();

    // Проверка длины и состава каждого слова
    final wordRegExp = RegExp(r'^[a-zA-Zа-яА-ЯёЁ]+$');
    for (final word in words) {
      if (word.length < 2 || word.length > 30) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Слова должны быть от 2 до 30 символов. Ошибка в: "$word"'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (!wordRegExp.hasMatch(word)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Слово должно содержать только буквы. Ошибка в: "$word"'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (playerName.isEmpty || words.length < wordsCount || _selectedTeam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, заполните все поля!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final player = PlayerData(
      id: currPlayer,
      name: playerName,
      words: words,
      attr: 0,
    );

    Provider.of<GameProvider>(context, listen: false).teams[_selectedTeam!].addPlayer(player);

    if (currPlayer < settings.numberOfPlayers - 1) {
      setState(() {
        Provider.of<GameProvider>(context, listen: false).currentPlayer++;
        for (var controller in _wordControllers) {
          controller.clear();
        }
        _nameController.clear();
        _selectedTeam = null;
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
      appBar: AppBar(
        title: Text("Игрок ${Provider.of<GameProvider>(context, listen: false).currentPlayer + 1} — ввод слов"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Имя игрока",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              style: const TextStyle(fontSize: 18),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 30),
            ..._wordControllers.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextField(
                  controller: entry.value,
                  decoration: InputDecoration(
                    labelText: "Слово ${entry.key + 1}",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  style: const TextStyle(fontSize: 18),
                  textInputAction: entry.key == wordsCount - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                ),
              ),
            ),
            const SizedBox(height: 30),
            InputDecorator(
              decoration: InputDecoration(
                labelText: "Выберите команду",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedTeam,
                  isExpanded: true,
                  hint: const Text("Команда не выбрана"),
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
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _submitWords,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 6,
                backgroundColor: Colors.deepPurpleAccent,
              ),
              child: const Text(
                'Сохранить',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
