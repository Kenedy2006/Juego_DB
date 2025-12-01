import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/character.dart';

class ApiService {
  static const String baseUrl = 'https://dragonball-api.com/api/characters';
  
  // Cache simple en memoria para no saturar la API
  List<Character> _cachedCharacters = [];

  Future<List<Character>> getAllCharacters() async {
    if (_cachedCharacters.isNotEmpty) return _cachedCharacters;

    try {
      // Pedimos 50 personajes para tener variedad
      final response = await http.get(Uri.parse('$baseUrl?limit=50'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic> items = body['items'];
        _cachedCharacters = items.map((json) => Character.fromJson(json)).toList();
        return _cachedCharacters;
      } else {
        throw Exception('Error al cargar personajes');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Map<String, dynamic>> getGameRound() async {
    final characters = await getAllCharacters();
    if (characters.length < 3) throw Exception('No hay suficientes personajes');

    final random = Random();
    
    // Elegir el personaje correcto
    final correctCharacter = characters[random.nextInt(characters.length)];
    
    // Elegir 2 distractores diferentes
    final Set<Character> optionsSet = {correctCharacter};
    while (optionsSet.length < 3) {
      final distractor = characters[random.nextInt(characters.length)];
      if (distractor.id != correctCharacter.id) {
        optionsSet.add(distractor);
      }
    }

    final options = optionsSet.toList();
    options.shuffle(); // Barajar las opciones

    return {
      'correct': correctCharacter,
      'options': options,
    };
  }
}
