import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart';
import '../models/flashcard.dart';
import 'package:uuid/uuid.dart';

class TriviaService {
  static const String _baseUrl = 'https://opentdb.com/api.php';
  final _uuid = const Uuid();

  // Map our categories to Open Trivia DB IDs
  final Map<String, int> _categoryMap = {
    'Science': 17,
    'Geography': 22,
    'History': 23,
    'Space': 17, // Shared with Science in OTDB
    'Psychology': 9, // General Knowledge
    'Technology': 18,
    'Food': 9, // General Knowledge
    'Mythology': 20,
    'Business': 24, // Politics/Economics in some contexts, but let's use 9 for safety or 24 for politics
    'Art': 25,
    'Sports': 21,
    'Computers': 18,
    'Mathematics': 19,
    'General': 9,
  };

  String _decodeHtmlEntities(String html) {
    final document = parse(html);
    return document.body?.text ?? html;
  }

  Future<List<Flashcard>> fetchQuestions({
    required String topic,
    int amount = 10,
  }) async {
    final categoryId = _categoryMap[topic] ?? 9;
    final url = Uri.parse('$_baseUrl?amount=$amount&category=$categoryId&type=multiple');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['response_code'] == 0) {
          final List results = data['results'];
          return results.map((q) {
            return Flashcard(
              id: _uuid.v4(),
              question: _decodeHtmlEntities(q['question']),
              answer: _decodeHtmlEntities(q['correct_answer']),
              category: topic,
            );
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching trivia: $e');
      return [];
    }
  }
}
