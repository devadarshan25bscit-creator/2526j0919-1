import 'package:flutter/material.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Core categories organizing Formly's step-by-step form guides.
enum GuideCategory {
  government(
    'Government',
    'IDs, passports & public services',
    Icons.account_balance_rounded,
  ),
  education(
    'Education',
    'Admissions, aid & exam forms',
    Icons.school_rounded,
  ),
  employment(
    'Employment',
    'Job applications & HR onboarding',
    Icons.work_outline_rounded,
  ),
  banking(
    'Banking',
    'Accounts, KYC & loan paperwork',
    Icons.savings_rounded,
  ),
  certificates(
    'Certificates',
    'Birth, income & official records',
    Icons.verified_outlined,
  ),
  personalDocuments(
    'Personal Documents',
    'Claims, leases & everyday forms',
    Icons.folder_shared_rounded,
  );

  const GuideCategory(this.label, this.description, this.icon);

  final String label;
  final String description;
  final IconData icon;

  /// Returns an accessible foreground/background tone pair for the current theme.
  SemanticTone toneFor(FormlyPalette palette, {bool isDark = false}) {
    return switch (this) {
      GuideCategory.government => SemanticTone(
        foreground: isDark ? AppColors.indigo300 : AppColors.indigo700,
        background: isDark ? const Color(0xFF252E5B) : AppColors.indigo50,
      ),
      GuideCategory.education => palette.warning,
      GuideCategory.employment => palette.success,
      GuideCategory.banking => palette.info,
      GuideCategory.certificates => SemanticTone(
        foreground: isDark ? AppColors.blue300 : AppColors.blue700,
        background: isDark ? const Color(0xFF172D5C) : AppColors.blue50,
      ),
      GuideCategory.personalDocuments => palette.danger,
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
    this.keywords = const [],
    this.popularityScore = 75,
    this.publishedDaysAgo = 7,
    this.isRecommended = false,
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
  final List<String> keywords;
  final int popularityScore;
  final int publishedDaysAgo;
  final bool isRecommended;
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
      keywords: keywords,
      popularityScore: popularityScore,
      publishedDaysAgo: publishedDaysAgo,
      isRecommended: isRecommended,
      lastViewedAt: lastViewedAt ?? this.lastViewedAt,
    );
  }
}
