import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class PracticeAttempt {
  final String word;
  final double accuracy;
  final DateTime timestamp;
  final Map<String, double> phonemeScores;
  final List<String> errors;

  PracticeAttempt({
    required this.word,
    required this.accuracy,
    required this.timestamp,
    required this.phonemeScores,
    required this.errors,
  });

  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'accuracy': accuracy,
      'timestamp': timestamp.toIso8601String(),
      'phoneme_scores': phonemeScores,
      'errors': errors,
    };
  }

  factory PracticeAttempt.fromMap(Map<String, dynamic> map) {
    return PracticeAttempt(
      word: map['word'] ?? '',
      accuracy: (map['accuracy'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
      phonemeScores: Map<String, double>.from(map['phoneme_scores'] ?? {}),
      errors: List<String>.from(map['errors'] ?? []),
    );
  }
}

class FirebaseService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? get currentUser => _auth.currentUser;

  Future<void> signInAnonymously() async {
    try {
      await _auth.signInAnonymously();
      notifyListeners();
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  Future<void> savePracticeAttempt(PracticeAttempt attempt) async {
    if (currentUser == null) {
      await signInAnonymously();
    }

    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('attempts')
        .add(attempt.toMap());
  }

  Future<List<PracticeAttempt>> getPracticeAttempts() async {
    if (currentUser == null) {
      await signInAnonymously();
    }

    final snapshot = await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('attempts')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PracticeAttempt.fromMap(doc.data()))
        .toList();
  }

  Future<List<PracticeAttempt>> getWeeklyAttempts() async {
    final attempts = await getPracticeAttempts();
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    return attempts.where((attempt) => attempt.timestamp.isAfter(weekAgo)).toList();
  }

  Future<Map<String, double>> getWeakPhonemes() async {
    final attempts = await getPracticeAttempts();
    final phonemeErrors = <String, List<double>>{};

    for (var attempt in attempts) {
      attempt.phonemeScores.forEach((phoneme, score) {
        phonemeErrors.putIfAbsent(phoneme, () => []).add(score);
      });
    }

    final weakPhonemes = <String, double>{};
    phonemeErrors.forEach((phoneme, scores) {
      final avgScore = scores.reduce((a, b) => a + b) / scores.length;
      if (avgScore < 70.0) {
        weakPhonemes[phoneme] = avgScore;
      }
    });

    return weakPhonemes;
  }
}

