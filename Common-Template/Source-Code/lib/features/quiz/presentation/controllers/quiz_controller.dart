import 'package:flutter/foundation.dart';
import 'package:formly/features/quiz/domain/quiz_models.dart';

/// Performance totals for a single [QuizTopic] in the current session.
class TopicPerformance {
  const TopicPerformance({
    required this.topic,
    required this.correct,
    required this.total,
  });

  final QuizTopic topic;
  final int correct;
  final int total;

  double get ratio => total <= 0 ? 0 : correct / total;
}

/// Manages multi-topic Formly quizzes, full answer review history,
/// per-topic performance summaries, best scores, and retry-missed rounds.
class QuizController extends ChangeNotifier {
  QuizController({List<QuizQuestion>? questions})
    : _allQuestions = questions ?? formlyQuizQuestions;

  final List<QuizQuestion> _allQuestions;
  final Map<QuizTopic, int> _bestByTopic = {};
  final Map<String, int> _answersByQuestionId = {};

  QuizTopic? _activeTopic;
  bool _isRetryMissedRound = false;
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
  bool get isRetryMissedRound => _isRetryMissedRound;
  String get activeTopicLabel => _isRetryMissedRound
      ? 'Missed Questions'
      : (_activeTopic?.label ?? 'Mixed Challenge');

  int get currentIndex => _currentIndex;
  int? get selectedOption => _selectedOption;
  int get score => _score;
  int get incorrectCount =>
      (questions.length - _score).clamp(0, questions.length);
  int get bestScore => _bestScore;
  bool get completed => _completed;
  bool get hasAnswered => _selectedOption != null;
  QuizQuestion get currentQuestion => questions[_currentIndex];
  bool get isLastQuestion => _currentIndex == questions.length - 1;

  int? answerFor(String questionId) => _answersByQuestionId[questionId];

  bool isCorrectAnswer(QuizQuestion question) =>
      _answersByQuestionId[question.id] == question.correctIndex;

  List<QuizQuestion> get missedQuestions => questions
      .where((question) => !isCorrectAnswer(question))
      .toList(growable: false);

  List<TopicPerformance> get topicBreakdown {
    final counts = <QuizTopic, ({int correct, int total})>{};
    for (final question in questions) {
      final existing = counts[question.topic] ?? (correct: 0, total: 0);
      counts[question.topic] = (
        correct: existing.correct + (isCorrectAnswer(question) ? 1 : 0),
        total: existing.total + 1,
      );
    }
    return [
      for (final entry in counts.entries)
        TopicPerformance(
          topic: entry.key,
          correct: entry.value.correct,
          total: entry.value.total,
        ),
    ];
  }

  int questionCountFor(QuizTopic topic) {
    return _allQuestions.where((q) => q.topic == topic).length;
  }

  int bestScoreFor(QuizTopic topic) => _bestByTopic[topic] ?? 0;

  double get accuracyPercent =>
      questions.isEmpty ? 0 : (_score / questions.length) * 100;

  /// Starts a quiz for a specific [QuizTopic], or all topics when [topic] is null.
  void startQuiz(QuizTopic? topic) {
    _activeTopic = topic;
    _isRetryMissedRound = false;
    _sessionQuestions = topic == null
        ? List<QuizQuestion>.of(_allQuestions)
        : _allQuestions.where((q) => q.topic == topic).toList(growable: false);
    _resetSessionState();
  }

  /// Launches a focused retry round containing only questions missed in the
  /// previous session.
  void retryMissedOnly() {
    final missed = missedQuestions;
    if (missed.isEmpty) {
      restart();
      return;
    }
    _isRetryMissedRound = true;
    _sessionQuestions = List<QuizQuestion>.of(missed);
    _resetSessionState();
  }

  void _resetSessionState() {
    _answersByQuestionId.clear();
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
    _answersByQuestionId[currentQuestion.id] = index;
    if (index == currentQuestion.correctIndex) {
      _score++;
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_selectedOption == null) return;
    if (isLastQuestion) {
      _completed = true;
      if (!_isRetryMissedRound) {
        if (_score > _bestScore) {
          _bestScore = _score;
        }
        final topic = _activeTopic;
        if (topic != null && _score > (_bestByTopic[topic] ?? 0)) {
          _bestByTopic[topic] = _score;
        }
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
    _isRetryMissedRound = false;
    notifyListeners();
  }
}
