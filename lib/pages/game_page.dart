import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/api_service.dart';
import '../widgets/option_button.dart';
import '../widgets/character_card.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final ApiService _apiService = ApiService();
  Character? correctCharacter;
  List<Character> options = [];
  bool isLoading = true;
  bool hasAnswered = false;

  @override
  void initState() {
    super.initState();
    _loadNewRound();
  }

  Future<void> _loadNewRound() async {
    setState(() {
      isLoading = true;
      hasAnswered = false;
      correctCharacter = null;
      options = [];
    });

    try {
      final roundData = await _apiService.getGameRound();
      if (mounted) {
        setState(() {
          correctCharacter = roundData['correct'];
          options = roundData['options'];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => isLoading = false);
      }
    }
  }

  void _checkAnswer(Character selected) {
    if (hasAnswered) return;
    
    setState(() => hasAnswered = true);

    final isCorrect = selected.id == correctCharacter!.id;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isCorrect ? '¡Correcto! 🎉' : 'Incorrecto 😢'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isCorrect 
              ? '¡Has adivinado el personaje!' 
              : 'El personaje era ${correctCharacter!.name}'),
            const SizedBox(height: 20),
            if (correctCharacter != null)
              CharacterCard(character: correctCharacter!, showSaveButton: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _loadNewRound();
            },
            child: const Text('Siguiente Ronda'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adivina el Personaje')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : correctCharacter == null
              ? const Center(child: Text('Error al cargar el juego'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(Icons.help_outline, size: 60, color: Colors.orange),
                              const SizedBox(height: 10),
                              const Text(
                                '¿Quién es este personaje?',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const Divider(),
                              _buildClueRow('Raza', correctCharacter!.race),
                              _buildClueRow('Planeta', correctCharacter!.originPlanet),
                              _buildClueRow('Género', correctCharacter!.gender),
                              _buildClueRow('Afiliación', correctCharacter!.affiliation),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      ...options.map((char) => OptionButton(
                            text: char.name,
                            onPressed: () => _checkAnswer(char),
                          )),
                    ],
                  ),
                ),
    );
  }

  Widget _buildClueRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
