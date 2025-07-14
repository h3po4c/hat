import 'package:flutter/material.dart';
import 'package:hat/create_teams_screen.dart';
import 'game_provider.dart';
import 'package:provider/provider.dart';
import 'defines.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _controllerNumPlayers = TextEditingController(text: '8');
  final TextEditingController _controllerNumWords = TextEditingController(text: '5');
  final TextEditingController _controllerNumTeams = TextEditingController(text: '4');
  final TextEditingController _controllerTimer1 = TextEditingController(text: '30');
  final TextEditingController _controllerTimer2 = TextEditingController(text: '20');
  final TextEditingController _controllerTimer3 = TextEditingController(text: '10');

  @override
  void dispose() {
    _controllerNumPlayers.dispose(); // обязательно чистим контроллер
    _controllerNumWords.dispose();
    _controllerNumTeams.dispose();
    _controllerTimer1.dispose();
    _controllerTimer2.dispose();
    _controllerTimer3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Игра'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _controllerNumPlayers,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Количество игроков',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _controllerNumWords,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Количество слов у одного игрока',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _controllerNumTeams,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Количество команд',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _controllerTimer1,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Время на 1 раунд',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _controllerTimer2,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Время на 2 раунд',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _controllerTimer3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Время на 3 раунд',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                if (_controllerNumPlayers.text.isEmpty ||
                  _controllerNumTeams.text.isEmpty ||
                  _controllerNumWords.text.isEmpty ||
                  _controllerTimer1.text.isEmpty ||
                  _controllerTimer2.text.isEmpty ||
                  _controllerTimer3.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Пожалуйста, заполните все поля!'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
                }
                final settings = GameSettings(
                  numberOfPlayers: int.parse(_controllerNumPlayers.text),
                  numberOfTeams: int.parse(_controllerNumTeams.text),
                  numberOfWordsPerPlayer: int.parse(_controllerNumWords.text),
                  timer1round: int.parse(_controllerTimer1.text),
                  timer2round: int.parse(_controllerTimer2.text),
                  timer3round: int.parse(_controllerTimer3.text)
                );
                Provider.of<GameProvider>(context, listen: false).setSettings(settings);
                Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateTeamsScreen()),
            );
              },
              child: const Text('Принять'),
            ),
          ],
        ),
      ),
    );
  }
}