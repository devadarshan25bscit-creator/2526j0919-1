import 'package:flutter/material.dart';

/// Represents a calm, encouraging achievement badge tied to real progress.
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.requirement,
    required this.icon,
    required this.rewardPoints,
    required this.earned,
  });

  final String id;
  final String title;
  final String requirement;
  final IconData icon;
  final int rewardPoints;
  final bool earned;
}

/// Progressive learning tier reached through guides, checklists, quizzes,
/// and steady streaks.
class LearningMilestone {
  const LearningMilestone({
    required this.title,
    required this.pointsRequired,
    required this.message,
  });

  final String title;
  final int pointsRequired;
  final String message;
}

/// Understated reward unlocked by completing key Formly actions.
class CompletionReward {
  const CompletionReward({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.points,
    required this.icon,
    required this.unlocked,
    required this.claimed,
  });

  final String id;
  final String title;
  final String subtitle;
  final int points;
  final IconData icon;
  final bool unlocked;
  final bool claimed;
}

/// Single day entry in the 7-day calm streak strip.
class DayActivity {
  const DayActivity({
    required this.label,
    required this.active,
    required this.isToday,
  });

  final String label;
  final bool active;
  final bool isToday;
}

/// Summary of the learner's current milestone progression.
class MilestoneStatus {
  const MilestoneStatus({
    required this.current,
    required this.totalPoints,
    this.next,
  });

  final LearningMilestone current;
  final LearningMilestone? next;
  final int totalPoints;

  double get progressToNext {
    final nextTier = next;
    if (nextTier == null) return 1;
    final span = nextTier.pointsRequired - current.pointsRequired;
    if (span <= 0) return 1;
    return ((totalPoints - current.pointsRequired) / span).clamp(0.0, 1.0);
  }

  int get pointsRemaining {
    final nextTier = next;
    if (nextTier == null) return 0;
    final diff = nextTier.pointsRequired - totalPoints;
    return diff < 0 ? 0 : diff;
  }
}

/// Input counts used to compute badges, milestones, and completion rewards.
class AchievementMetrics {
  const AchievementMetrics({
    required this.completedSteps,
    required this.completedGuides,
    required this.readyDocuments,
    required this.savedGuides,
    required this.quizAttempts,
    required this.masteredTopics,
    required this.currentStreak,
    required this.longestStreak,
  });

  final int completedSteps;
  final int completedGuides;
  final int readyDocuments;
  final int savedGuides;
  final int quizAttempts;
  final int masteredTopics;
  final int currentStreak;
  final int longestStreak;
}
