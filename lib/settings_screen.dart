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
  final TextEditingController _controllerNumPlayers = TextEditingController(
    text: '8',
  );
  final TextEditingController _controllerNumWords = TextEditingController(
    text: '5',
  );
  final TextEditingController _controllerNumTeams = TextEditingController(
    text: '4',
  );
  final TextEditingController _controllerTimer1 = TextEditingController(
    text: '30',
  );
  final TextEditingController _controllerTimer2 = TextEditingController(
    text: '20',
  );
  final TextEditingController _controllerTimer3 = TextEditingController(
    text: '10',
  );
  SkipSetting _skipConfig = SkipSetting.oneSkip;

  @override
  void dispose() {
    _controllerNumPlayers.dispose();
    _controllerNumWords.dispose();
    _controllerNumTeams.dispose();
    _controllerTimer1.dispose();
    _controllerTimer2.dispose();
    _controllerTimer3.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey[100],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки игры'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            const Text(
              'Основные настройки',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerNumPlayers,
              decoration: _inputDecoration('Количество игроков', Icons.person),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerNumWords,
              decoration: _inputDecoration('Слов на одного игрока', Icons.edit),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerNumTeams,
              decoration: _inputDecoration('Количество команд', Icons.group),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            const Text(
              'Время раундов (секунды)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerTimer1,
              decoration: _inputDecoration('Время 1-го раунда', Icons.timer),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerTimer2,
              decoration: _inputDecoration('Время 2-го раунда', Icons.timer),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerTimer3,
              decoration: _inputDecoration('Время 3-го раунда', Icons.timer),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<SkipSetting>(
              initialValue: _skipConfig,
              decoration: _inputDecoration(
                'Настройка пропуска слов',
                Icons.next_plan,
              ),
              isExpanded: true,
              onChanged: (newValue) {
                if (newValue != null) {
                  setState(() {
                    _skipConfig = newValue;
                  });
                }
              },
              items: [
                DropdownMenuItem(
                  value: SkipSetting.disabled,
                  child: Text('Нельзя пропускать'),
                ),
                DropdownMenuItem(
                  value: SkipSetting.oneSkip,
                  child: Text('Можно пропустить одно слово'),
                ),
                DropdownMenuItem(
                  value: SkipSetting.unimitted,
                  child: Text('Неограниченное количество'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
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
                    timer3round: int.parse(_controllerTimer3.text),
                    skipConfig: _skipConfig,
                  );
                  Provider.of<GameProvider>(
                    context,
                    listen: false,
                  ).setSettings(settings);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateTeamsScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Принять',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
