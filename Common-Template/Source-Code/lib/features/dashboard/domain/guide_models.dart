import 'package:flutter/material.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Categories used to organize Formly's step-by-step form guides.
enum GuideCategory {
  tax('Tax & Finance', Icons.account_balance_wallet_outlined),
  identity('Identity & ID', Icons.badge_outlined),
  education('Education', Icons.school_outlined),
  healthcare('Healthcare', Icons.health_and_safety_outlined),
  banking('Banking', Icons.savings_outlined),
  travel('Travel & Visa', Icons.flight_takeoff_outlined);

  const GuideCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  SemanticTone toneFor(FormlyPalette palette) {
    return switch (this) {
      GuideCategory.tax => palette.info,
      GuideCategory.identity => palette.success,
      GuideCategory.education => palette.warning,
      GuideCategory.healthcare => palette.danger,
      GuideCategory.banking => palette.info,
      GuideCategory.travel => palette.neutral,
    };
  }
}

/// Immutable model representing a Formly guide that helps users understand a form.
class FormGuide {
  const FormGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.readMinutes,
    required this.difficulty,
    required this.isFeatured,
    required this.checklist,
    required this.keySteps,
    this.lastViewedAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final GuideCategory category;
  final int readMinutes;
  final String difficulty;
  final bool isFeatured;
  final List<String> checklist;
  final List<String> keySteps;
  final DateTime? lastViewedAt;

  FormGuide copyWith({
    DateTime? lastViewedAt,
  }) {
    return FormGuide(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      readMinutes: readMinutes,
      difficulty: difficulty,
      isFeatured: isFeatured,
      checklist: checklist,
      keySteps: keySteps,
      lastViewedAt: lastViewedAt ?? this.lastViewedAt,
    );
  }
}
