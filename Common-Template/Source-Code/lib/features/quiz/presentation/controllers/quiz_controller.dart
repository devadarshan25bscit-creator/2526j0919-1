import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:formly/core/storage/formly_local_store.dart';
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

/// Persisted snapshot of a completed Formly quiz attempt.
class QuizAttempt {
  const QuizAttempt({
    required this.topicLabel,
    this.topic,
    required this.score,
    required this.total,
    required this.completedAt,
  });

  final String topicLabel;
  final QuizTopic? topic;
  final int score;
  final int total;
  final DateTime completedAt;

  double get accuracyPercent => total <= 0 ? 0 : (score / total) * 100;

  Map<String, Object?> toJson() => {
    'topicLabel': topicLabel,
    'topic': topic?.name,
    'score': score,
    'total': total,
    'completedAt': completedAt.millisecondsSinceEpoch,
  };

  static QuizAttempt? fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final topicLabel = raw['topicLabel'];
    final score = raw['score'];
    final total = raw['total'];
    final completedAt = raw['completedAt'];
    if (topicLabel is! String ||
        score is! int ||
        total is! int ||
        completedAt is! int) {
      return null;
    }
    final topicName = raw['topic'];
    QuizTopic? parsedTopic;
    if (topicName is String) {
      for (final candidate in QuizTopic.values) {
        if (candidate.name == topicName) {
          parsedTopic = candidate;
          break;
        }
      }
    }
    return QuizAttempt(
      topicLabel: topicLabel,
      topic: parsedTopic,
      score: score,
      total: total,
      completedAt: DateTime.fromMillisecondsSinceEpoch(completedAt),
    );
  }
}

/// Manages multi-topic Formly quizzes, full answer review history,
/// per-topic performance summaries, persisted best scores, attempt history,
/// and retry-missed rounds.
class QuizController extends ChangeNotifier {
  QuizController({
    List<QuizQuestion>? questions,
    FormlyLocalStore? localStore,
  }) : _allQuestions = questions ?? formlyQuizQuestions,
       _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  static const int _maxStoredAttempts = 20;

  final List<QuizQuestion> _allQuestions;
  final FormlyLocalStore _localStore;
  final Map<QuizTopic, int> _bestByTopic = {};
  final Map<String, int> _answersByQuestionId = {};
  final List<QuizAttempt> _attempts = [];

  QuizTopic? _activeTopic;
  bool _isRetryMissedRound = false;
  List<QuizQuestion> _sessionQuestions = const [];
  bool _inSession = false;
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  int _bestScore = 0;
  bool _completed = false;

  void _hydrate() {
    final raw = _localStore.readQuizStatsJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return;

      final bestScore = decoded['bestScore'];
      if (bestScore is int && bestScore >= 0) {
        _bestScore = bestScore;
      }

      final bestByTopic = decoded['bestByTopic'];
      if (bestByTopic is Map<Object?, Object?>) {
        for (final entry in bestByTopic.entries) {
          final key = entry.key;
          final value = entry.value;
          if (key is! String || value is! int || value < 0) continue;
          for (final topic in QuizTopic.values) {
            if (topic.name == key) {
              _bestByTopic[topic] = value;
              break;
            }
          }
        }
      }

      final rawAttempts = decoded['attempts'];
      if (rawAttempts is List<Object?>) {
        for (final item in rawAttempts) {
          final parsed = QuizAttempt.fromJson(item);
          if (parsed != null) {
            _attempts.add(parsed);
          }
        }
      }
    } on FormatException {
      // Ignore corrupt local quiz stats.
    }
  }

  void _persist() {
    final encoded = jsonEncode({
      'bestScore': _bestScore,
      'bestByTopic': {
        for (final entry in _bestByTopic.entries) entry.key.name: entry.value,
      },
      'attempts': [
        for (final attempt in _attempts.take(_maxStoredAttempts))
          attempt.toJson(),
      ],
    });
    unawaited(_localStore.writeQuizStatsJson(encoded));
  }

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

  List<QuizAttempt> get recentAttempts => List.unmodifiable(_attempts);
  int get totalAttempts => _attempts.length;
  QuizAttempt? get latestAttempt => _attempts.isEmpty ? null : _attempts.first;

  int get masteredTopicsCount => QuizTopic.values.where((topic) {
    final total = questionCountFor(topic);
    return total > 0 && bestScoreFor(topic) / total >= 0.75;
  }).length;

  double get averageAccuracyPercent {
    if (_attempts.isEmpty) return 0;
    final sum = _attempts.fold<double>(
      0,
      (acc, attempt) => acc + attempt.accuracyPercent,
    );
    return sum / _attempts.length;
  }

  double get bestTopicAveragePercent {
    var totalBest = 0;
    var totalPossible = 0;
    for (final topic in QuizTopic.values) {
      final count = questionCountFor(topic);
      if (count <= 0) continue;
      final best = bestScoreFor(topic);
      if (best > 0) {
        totalBest += best;
        totalPossible += count;
      }
    }
    if (totalPossible == 0) return 0;
    return (totalBest / totalPossible) * 100;
  }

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
        _attempts.insert(
          0,
          QuizAttempt(
            topicLabel: activeTopicLabel,
            topic: topic,
            score: _score,
            total: questions.length,
            completedAt: DateTime.now(),
          ),
        );
        if (_attempts.length > _maxStoredAttempts) {
          _attempts.removeRange(_maxStoredAttempts, _attempts.length);
        }
        _persist();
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
