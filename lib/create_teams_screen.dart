import 'package:flutter/material.dart';
import 'package:hat/input_words_screen.dart';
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
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    teamsCount = settings.numberOfTeams;

    _teamControllers = List.generate(
      teamsCount,
      (team) => TextEditingController(text: 'Команда ${team + 1}'),
    );
  }

  @override
  void dispose() {
    for (var controller in _teamControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submitTeams() {
    if (!_formKey.currentState!.validate()) {
      // Если форма невалидна — ничего не делаем
      return;
    }

    final settings = Provider.of<GameProvider>(context, listen: false).settings!;
    List<String> teamNames = _teamControllers.map((c) => c.text.trim()).toList();

    for (int i = 0; i < settings.numberOfTeams; i++) {
      TeamData team = TeamData(
        teamId: i,
        teamName: teamNames[i],
      );
      Provider.of<GameProvider>(context, listen: false).addTeam(team);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const InputWordsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Введите названия команд"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 8),
              ..._teamControllers.asMap().entries.map(
                (entry) {
                  int index = entry.key;
                  TextEditingController controller = entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextFormField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: "Название команды ${index + 1}",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.group),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Пожалуйста, введите название команды';
                        }
                        return null;
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  onPressed: _submitTeams,
                  child: const Text(
                    'Сохранить',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
