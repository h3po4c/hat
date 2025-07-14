import 'package:flutter/material.dart';
import 'input_words_screen.dart';

class GiveToAnotherPlayerScreen extends StatelessWidget{
  const GiveToAnotherPlayerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Шляпа 🎩'),
        centerTitle: true,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InputWordsScreen()),
            );
          },
          child: const Text(
            'Передайте телефон следующему игроку',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}