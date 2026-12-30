import 'package:flutter/foundation.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';

/// Manages multi-topic Formly quizzes across Forms, Eligibility, Documents,
/// and Procedures—plus a Mixed Challenge round.
class QuizController extends ChangeNotifier {
  QuizController({List<QuizQuestion>? questions})
    : _allQuestions = questions ?? formlyQuizQuestions;

  final List<QuizQuestion> _allQuestions;
  final Map<QuizTopic, int> _bestByTopic = {};

  QuizTopic? _activeTopic;
  List<QuizQuestion> _sessionQuestions = const [];
  bool _inSession = false;
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  int _bestScore = 0;
  bool _completed = false;

  List<QuizQuestion> get allQuestions => _allQuestions;
  List<QuizQuestion> get questions =>
      _sessionQuestions.isEmpty ? _allQuestions : _sessionQuestions;

  bool get inSession => _inSession;
  QuizTopic? get activeTopic => _activeTopic;
  String get activeTopicLabel => _activeTopic?.label ?? 'Mixed Challenge';
  int get currentIndex => _currentIndex;
  int? get selectedOption => _selectedOption;
  int get score => _score;
  int get bestScore => _bestScore;
  bool get completed => _completed;
  bool get hasAnswered => _selectedOption != null;
  QuizQuestion get currentQuestion => questions[_currentIndex];
  bool get isLastQuestion => _currentIndex == questions.length - 1;

  int questionCountFor(QuizTopic topic) {
    return _allQuestions.where((q) => q.topic == topic).length;
  }

  int bestScoreFor(QuizTopic topic) => _bestByTopic[topic] ?? 0;

  double get accuracyPercent =>
      questions.isEmpty ? 0 : (_score / questions.length) * 100;

  /// Starts a quiz for a specific [QuizTopic], or all topics when [topic] is null.
  void startQuiz(QuizTopic? topic) {
    _activeTopic = topic;
    _sessionQuestions = topic == null
        ? List<QuizQuestion>.of(_allQuestions)
        : _allQuestions.where((q) => q.topic == topic).toList(growable: false);
    _inSession = true;
    _currentIndex = 0;
    _selectedOption = null;
    _score = 0;
    _completed = false;
    notifyListeners();
  }

  void selectOption(int index) {
    if (_selectedOption != null || _completed || !_inSession) return;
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
      final topic = _activeTopic;
      if (topic != null && _score > (_bestByTopic[topic] ?? 0)) {
        _bestByTopic[topic] = _score;
      }
    } else {
      _currentIndex++;
      _selectedOption = null;
    }
    notifyListeners();
  }

  void restart() {
    startQuiz(_activeTopic);
  }

  void exitToHub() {
    _inSession = false;
    _completed = false;
    _selectedOption = null;
    notifyListeners();
  }
}
