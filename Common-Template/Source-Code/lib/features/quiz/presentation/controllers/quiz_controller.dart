import 'package:flutter/foundation.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';

/// Tracks active quiz progress, selected answers, score, and best score.
class QuizController extends ChangeNotifier {
  QuizController({List<QuizQuestion>? questions})
    : _questions = questions ?? formlyQuizQuestions;

  final List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  int _bestScore = 0;
  bool _completed = false;

  List<QuizQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  int? get selectedOption => _selectedOption;
  int get score => _score;
  int get bestScore => _bestScore;
  bool get completed => _completed;
  bool get hasAnswered => _selectedOption != null;
  QuizQuestion get currentQuestion => _questions[_currentIndex];
  bool get isLastQuestion => _currentIndex == _questions.length - 1;

  void selectOption(int index) {
    if (_selectedOption != null || _completed) return;
    _selectedOption = index;
    if (index == currentQuestion.correctIndex) {
      _score++;
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_selectedOption == null) return;
    if (isLastQuestion) {
      _completed = true;
      if (_score > _bestScore) {
        _bestScore = _score;
      }
    } else {
      _currentIndex++;
      _selectedOption = null;
    }
    notifyListeners();
  }

  void restart() {
    _currentIndex = 0;
    _selectedOption = null;
    _score = 0;
    _completed = false;
    notifyListeners();
  }
}
