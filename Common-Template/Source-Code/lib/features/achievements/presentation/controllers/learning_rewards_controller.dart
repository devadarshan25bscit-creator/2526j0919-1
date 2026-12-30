import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/achievements/domain/achievement_models.dart';

/// Persists calm learning streaks, achievement badge progress, milestone tiers,
/// and claimable completion rewards locally on device.
class LearningRewardsController extends ChangeNotifier {
  LearningRewardsController({FormlyLocalStore? localStore})
    : _localStore = localStore ?? InMemoryLocalStore() {
    _hydrate();
  }

  static const List<LearningMilestone> milestones = [
    LearningMilestone(
      title: 'Getting Started',
      pointsRequired: 0,
      message: 'Every confident application begins with one small step.',
    ),
    LearningMilestone(
      title: 'Organized Applicant',
      pointsRequired: 40,
      message: 'You are building reliable habits for paperwork.',
    ),
    LearningMilestone(
      title: 'Confident Learner',
      pointsRequired: 100,
      message: 'Your form knowledge is steadily growing stronger.',
    ),
    LearningMilestone(
      title: 'Form Specialist',
      pointsRequired: 180,
      message: 'You can navigate checklists, fees, and steps with ease.',
    ),
    LearningMilestone(
      title: 'Formly Scholar',
      pointsRequired: 280,
      message: 'Outstanding consistency across guides and quizzes.',
    ),
  ];

  final FormlyLocalStore _localStore;
  final Set<String> _activeDateKeys = {};
  final Set<String> _claimedRewardIds = {};

  void _hydrate() {
    final raw = _localStore.readLearningActivityJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return;

      final dates = decoded['activeDates'];
      if (dates is List<Object?>) {
        for (final item in dates) {
          if (item is String && item.length == 10) {
            _activeDateKeys.add(item);
          }
        }
      }

      final claimed = decoded['claimedRewards'];
      if (claimed is List<Object?>) {
        for (final item in claimed) {
          if (item is String && item.isNotEmpty) {
            _claimedRewardIds.add(item);
          }
        }
      }
    } on FormatException {
      // Ignore corrupt local learning activity data.
    }
  }

  void _persist() {
    final sortedDates = _activeDateKeys.toList()..sort();
    final encoded = jsonEncode({
      'activeDates': sortedDates,
      'claimedRewards': _claimedRewardIds.toList(),
    });
    unawaited(_localStore.writeLearningActivityJson(encoded));
  }

  Set<String> get activeDateKeys => Set.unmodifiable(_activeDateKeys);
  Set<String> get claimedRewardIds => Set.unmodifiable(_claimedRewardIds);
  int get totalActiveDays => _activeDateKeys.length;

  /// Records a learning action for [now] (defaults to today). Idempotent per day.
  void recordActivity({DateTime? now}) {
    final key = _dateKey(now ?? DateTime.now());
    if (_activeDateKeys.add(key)) {
      _persist();
      notifyListeners();
    }
  }

  /// Marks an unlocked completion reward as claimed/acknowledged.
  void claimReward(String rewardId) {
    if (_claimedRewardIds.add(rewardId)) {
      _persist();
      notifyListeners();
    }
  }

  bool isActiveToday({DateTime? now}) {
    return _activeDateKeys.contains(_dateKey(now ?? DateTime.now()));
  }

  /// Computes consecutive active days ending today (or yesterday so users
  /// keep a warm active streak before today's session finishes).
  int currentStreak({DateTime? now}) {
    if (_activeDateKeys.isEmpty) return 0;
    final today = _dateOnly(now ?? DateTime.now());
    var cursor = _activeDateKeys.contains(_dateKey(today))
        ? today
        : today.subtract(const Duration(days: 1));
    var count = 0;
    while (_activeDateKeys.contains(_dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// Longest consecutive run of active days ever recorded locally.
  int get longestStreak {
    if (_activeDateKeys.isEmpty) return 0;
    final parsed = _activeDateKeys
        .map(_parseDateKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (parsed.isEmpty) return 0;

    var longest = 1;
    var run = 1;
    for (var i = 1; i < parsed.length; i++) {
      final diff = parsed[i].difference(parsed[i - 1]).inDays;
      if (diff == 1) {
        run++;
        if (run > longest) longest = run;
      } else if (diff > 1) {
        run = 1;
      }
    }
    return longest;
  }

  /// Builds the calm last-7-days activity strip ending on [now].
  List<DayActivity> recentSevenDays({DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return [
      for (var offset = 6; offset >= 0; offset--)
        () {
          final day = today.subtract(Duration(days: offset));
          final key = _dateKey(day);
          return DayActivity(
            label: labels[day.weekday - 1],
            active: _activeDateKeys.contains(key),
            isToday: offset == 0,
          );
        }(),
    ];
  }

  List<AchievementBadge> evaluateBadges(AchievementMetrics metrics) {
    return [
      AchievementBadge(
        id: 'badge-first-step',
        title: 'First Step',
        requirement: 'Complete 1 guide step',
        icon: Icons.directions_walk_rounded,
        rewardPoints: 15,
        earned: metrics.completedSteps >= 1,
      ),
      AchievementBadge(
        id: 'badge-guide-finisher',
        title: 'Guide Finisher',
        requirement: 'Finish 1 full guide',
        icon: Icons.task_alt_rounded,
        rewardPoints: 40,
        earned: metrics.completedGuides >= 1,
      ),
      AchievementBadge(
        id: 'badge-checklist-ready',
        title: 'Checklist Ready',
        requirement: 'Mark 3 docs ready',
        icon: Icons.fact_check_outlined,
        rewardPoints: 25,
        earned: metrics.readyDocuments >= 3,
      ),
      AchievementBadge(
        id: 'badge-quiz-explorer',
        title: 'Quiz Explorer',
        requirement: 'Finish 1 quiz round',
        icon: Icons.quiz_outlined,
        rewardPoints: 20,
        earned: metrics.quizAttempts >= 1,
      ),
      AchievementBadge(
        id: 'badge-topic-master',
        title: 'Topic Master',
        requirement: 'Score 75%+ on a topic',
        icon: Icons.workspace_premium_outlined,
        rewardPoints: 45,
        earned: metrics.masteredTopics >= 1,
      ),
      AchievementBadge(
        id: 'badge-steady-streak',
        title: 'Steady Rhythm',
        requirement: 'Reach a 2-day streak',
        icon: Icons.local_fire_department_outlined,
        rewardPoints: 30,
        earned: metrics.longestStreak >= 2,
      ),
    ];
  }

  List<CompletionReward> evaluateRewards(AchievementMetrics metrics) {
    return [
      CompletionReward(
        id: 'reward-first-guide',
        title: 'Guide Completion Bonus',
        subtitle: 'Completed your first step-by-step guide',
        points: 35,
        icon: Icons.menu_book_rounded,
        unlocked: metrics.completedGuides >= 1,
        claimed: _claimedRewardIds.contains('reward-first-guide'),
      ),
      CompletionReward(
        id: 'reward-quiz-milestone',
        title: 'Quiz Confidence Reward',
        subtitle: 'Mastered at least one Formly quiz topic',
        points: 30,
        icon: Icons.emoji_events_outlined,
        unlocked: metrics.masteredTopics >= 1,
        claimed: _claimedRewardIds.contains('reward-quiz-milestone'),
      ),
      CompletionReward(
        id: 'reward-docs-prepared',
        title: 'Prepared Applicant Pack',
        subtitle: 'Marked 3 or more documents ready',
        points: 20,
        icon: Icons.inventory_2_outlined,
        unlocked: metrics.readyDocuments >= 3,
        claimed: _claimedRewardIds.contains('reward-docs-prepared'),
      ),
      CompletionReward(
        id: 'reward-streak-3',
        title: 'Steady Learner Bonus',
        subtitle: 'Learned on 3 consecutive days',
        points: 40,
        icon: Icons.auto_awesome_outlined,
        unlocked: metrics.longestStreak >= 3,
        claimed: _claimedRewardIds.contains('reward-streak-3'),
      ),
    ];
  }

  int computeTotalPoints(AchievementMetrics metrics) {
    final badgePoints = evaluateBadges(metrics)
        .where((badge) => badge.earned)
        .fold<int>(0, (sum, badge) => sum + badge.rewardPoints);
    final claimedBonus = evaluateRewards(metrics)
        .where((reward) => reward.unlocked && reward.claimed)
        .fold<int>(0, (sum, reward) => sum + reward.points);
    final activityPoints =
        (metrics.completedSteps * 5) +
        (metrics.completedGuides * 20) +
        (metrics.quizAttempts * 10);
    return badgePoints + claimedBonus + activityPoints;
  }

  MilestoneStatus evaluateMilestone(AchievementMetrics metrics) {
    final totalPoints = computeTotalPoints(metrics);
    var current = milestones.first;
    LearningMilestone? next;
    for (var i = 0; i < milestones.length; i++) {
      final tier = milestones[i];
      if (totalPoints >= tier.pointsRequired) {
        current = tier;
        next = i + 1 < milestones.length ? milestones[i + 1] : null;
      } else {
        break;
      }
    }
    return MilestoneStatus(
      current: current,
      next: next,
      totalPoints: totalPoints,
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _dateKey(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }
}
