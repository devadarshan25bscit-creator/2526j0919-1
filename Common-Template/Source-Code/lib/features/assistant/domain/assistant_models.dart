import 'package:flutter/material.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Sender role for each message in the conversational Formly assistant.
enum AssistantRole { user, assistant }

/// Detected user intent used to pull the right verified section from a guide.
enum AssistantIntent {
  documents,
  eligibility,
  fees,
  deadlines,
  steps,
  links,
  sampleFields,
  overview,
  categoryBrowse,
  greeting,
  help,
  fallback,
}

/// Curated prompt chip shown on the welcome card or under assistant replies.
class AssistantSuggestion {
  const AssistantSuggestion({
    required this.label,
    required this.query,
    this.icon = Icons.auto_awesome_outlined,
  });

  final String label;
  final String query;
  final IconData icon;
}

/// Single chat message in the Formly assistant thread.
class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.sourceGuides = const [],
    this.followUpSuggestions = const [],
    this.isVerified = false,
  });

  final String id;
  final AssistantRole role;
  final String text;
  final DateTime timestamp;
  final List<FormGuide> sourceGuides;
  final List<AssistantSuggestion> followUpSuggestions;
  final bool isVerified;
}

/// Structured output produced by the offline verified assistant engine.
class AssistantReply {
  const AssistantReply({
    required this.text,
    required this.intent,
    this.sourceGuides = const [],
    this.followUpSuggestions = const [],
    this.isVerified = false,
    this.focusGuide,
  });

  final String text;
  final AssistantIntent intent;
  final List<FormGuide> sourceGuides;
  final List<AssistantSuggestion> followUpSuggestions;
  final bool isVerified;
  final FormGuide? focusGuide;
}
