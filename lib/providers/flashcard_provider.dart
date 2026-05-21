import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import 'package:uuid/uuid.dart';
import '../services/trivia_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FlashcardProvider with ChangeNotifier {
  final _uuid = const Uuid();
  final _triviaService = TriviaService();
  final _db = FirebaseFirestore.instance;
  
  List<Flashcard> _flashcards = [];
  bool _isLoading = true;
  bool _isFetchingCloud = false;
  String? _activeCategory;
  // Local cache: category → list of flashcards
  final Map<String, List<Flashcard>> _categoryCache = {};

  FlashcardProvider() {
    _loadFromFirestore();
    _loadCacheFromPrefs(); // Load cached categories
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
    // If "All" reset filter
    if (topic == 'All') {
      _activeCategory = null;
      notifyListeners();
      return;
    }

    // Return cached cards if we already have them
    if (_categoryCache.containsKey(topic) && _categoryCache[topic]!.isNotEmpty) {
      _activeCategory = topic;
      notifyListeners();
      return;
    }

    // Otherwise fetch from API
    _isFetchingCloud = true;
    _activeCategory = topic;
    notifyListeners();

    try {
      final cloudCards = await _triviaService.fetchQuestions(topic: topic);
      if (cloudCards.isNotEmpty) {
        // Batch write to Firestore
        final batch = _db.batch();
        for (var card in cloudCards) {
          final ref = _db.collection('flashcards').doc(card.id);
          batch.set(ref, card.toJson());
        }
        await batch.commit();
        // Update in‑memory list and cache
        _flashcards.addAll(cloudCards);
        _categoryCache[topic] = cloudCards;
        await _saveCacheToPrefs();
      }
    } catch (e) {
      debugPrint('Error in generateDeck: $e');
    } finally {
      _isFetchingCloud = false;
      notifyListeners();
    }
  }
}

  // ---------- Cache persistence helpers ----------
  Future<void> _loadCacheFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('categoryCache');
    if (jsonString == null) return;
    final Map<String, dynamic> map = json.decode(jsonString);
    map.forEach((key, value) {
      final List<dynamic> list = value as List<dynamic>;
      _categoryCache[key] = list.map((e) => Flashcard.fromJson(e as Map<String, dynamic>)).toList();
    });
  }

  Future<void> _saveCacheToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> map = {};
    _categoryCache.forEach((key, list) {
      map[key] = list.map((e) => e.toJson()).toList();
    });
    await prefs.setString('categoryCache', json.encode(map));
  }
