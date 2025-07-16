import 'package:flutter/material.dart';
import 'package:hat/give_to_another.dart';
import 'game_provider.dart';
import 'package:provider/provider.dart';
import 'defines.dart';

class CreateTeamsScreen extends StatefulWidget {
  const CreateTeamsScreen({super.key});

  @override
  State<CreateTeamsScreen> createState() => _CreateTeamsScreenState();
}

class _CreateTeamsScreenState extends State<CreateTeamsScreen> {
  late List<TextEditingController> _teamControllers;
  late int teamsCount;


  @override
  void initState() {
    super.initState();

    // Получаем настройки из провайдера
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    teamsCount = settings.numberOfTeams;

    _teamControllers = List.generate(teamsCount, (team) => TextEditingController(text: 'Команда $team'));
  }

  @override
  void dispose() {
    for (var controller in _teamControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submitTeams() {
    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    List<String> teamNames = _teamControllers.map((c) => c.text).toList();

    for (int i = 0 ; i < settings.numberOfTeams; i++) {
      TeamData team = TeamData(
        teamId: i,
        teamName: teamNames[i],
      );
      Provider.of<GameProvider>(context, listen: false).addTeam(team);
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const GiveToAnotherPlayerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Введите названия команд")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            ..._teamControllers.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: TextField(
                  controller: entry.value,
                  decoration: InputDecoration(
                    labelText: "Название команды ${entry.key + 1}",
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitTeams,
              child: const Text('Сохранить'),
            )
          ],
        ),
      ),
    );
  }
}