import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../services/trivia_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FlashcardProvider with ChangeNotifier {
  final _uuid = const Uuid();
  final _triviaService = TriviaService();
  final _db = FirebaseFirestore.instance;
  
  List<Flashcard> _flashcards = [];
  bool _isLoading = true;
  bool _isFetchingCloud = false;
  String? _activeCategory;

  FlashcardProvider() {
    _loadFromFirestore();
  }

  String? get activeCategory => _activeCategory;

  List<Flashcard> get flashcards {
    if (_activeCategory == null || _activeCategory == 'All') {
      return [..._flashcards];
    }
    return _flashcards.where((card) => card.category == _activeCategory).toList();
  }
  bool get isLoading => _isLoading;
  bool get isFetchingCloud => _isFetchingCloud;

  Future<void> _loadFromFirestore() async {
    try {
      final snapshot = await _db.collection('flashcards').get();
      
      if (snapshot.docs.isNotEmpty) {
        _flashcards = snapshot.docs.map((doc) {
          final data = doc.data();
          return Flashcard.fromJson({...data, 'id': doc.id});
        }).toList();
      } else {
        await _initializeSampleData();
      }
    } catch (e) {
      debugPrint('Error loading from Firestore: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _initializeSampleData() async {
    final samples = [
      Flashcard(id: '1', question: 'What is the capital of France?', answer: 'Paris'),
      Flashcard(id: '2', question: 'What is 2 + 2?', answer: '4'),
      Flashcard(id: '3', question: 'Who wrote "Romeo and Juliet"?', answer: 'William Shakespeare'),
    ];
    
    for (var card in samples) {
      await _db.collection('flashcards').doc(card.id).set(card.toJson());
    }
    _flashcards = samples;
  }

  Future<void> addFlashcard(String question, String answer) async {
    final id = _uuid.v4();
    final newCard = Flashcard(
      id: id,
      question: question,
      answer: answer,
      category: _activeCategory == 'All' ? null : _activeCategory,
    );
    
    try {
      await _db.collection('flashcards').doc(id).set(newCard.toJson());
      _flashcards.add(newCard);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding to Firestore: $e');
    }
  }

  Future<void> updateFlashcard(String id, String question, String answer) async {
    try {
      await _db.collection('flashcards').doc(id).update({
        'question': question,
        'answer': answer,
      });
      
      final index = _flashcards.indexWhere((card) => card.id == id);
      if (index >= 0) {
        _flashcards[index] = _flashcards[index].copyWith(
          question: question,
          answer: answer,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating Firestore: $e');
    }
  }

  Future<void> deleteFlashcard(String id) async {
    try {
      await _db.collection('flashcards').doc(id).delete();
      _flashcards.removeWhere((card) => card.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting from Firestore: $e');
    }
  }

  void shuffleFlashcards() {
    _flashcards.shuffle();
    notifyListeners();
  }

  Future<void> generateDeck(String topic) async {
    if (topic == 'All') {
      _activeCategory = null;
      notifyListeners();
      return;
    }

    _isFetchingCloud = true;
    _activeCategory = topic;
    notifyListeners();

    try {
      final cloudCards = await _triviaService.fetchQuestions(topic: topic);
      
      if (cloudCards.isNotEmpty) {
        for (var card in cloudCards) {
          await _db.collection('flashcards').doc(card.id).set(card.toJson());
        }
        _flashcards.addAll(cloudCards);
      }
    } catch (e) {
      debugPrint('Error in generateDeck: $e');
    } finally {
      _isFetchingCloud = false;
      notifyListeners();
    }
  }
}
