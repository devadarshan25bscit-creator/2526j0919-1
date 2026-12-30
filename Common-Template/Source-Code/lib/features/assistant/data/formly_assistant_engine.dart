import 'package:flutter/material.dart';
import 'package:formly/features/assistant/domain/assistant_models.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Deterministic, offline assistant engine grounded exclusively in Formly's
/// verified [FormGuide] content—never invents fees, deadlines, or links.
class FormlyAssistantEngine {
  const FormlyAssistantEngine(this._guides);

  final List<FormGuide> _guides;

  static const Set<String> _stopWords = {
    'a',
    'an',
    'the',
    'is',
    'are',
    'am',
    'was',
    'were',
    'be',
    'to',
    'of',
    'in',
    'on',
    'for',
    'with',
    'at',
    'by',
    'from',
    'about',
    'into',
    'and',
    'or',
    'but',
    'if',
    'it',
    'its',
    'this',
    'that',
    'these',
    'those',
    'i',
    'me',
    'my',
    'we',
    'our',
    'you',
    'your',
    'do',
    'does',
    'did',
    'can',
    'could',
    'should',
    'would',
    'will',
    'need',
    'needs',
    'want',
    'what',
    'which',
    'who',
    'when',
    'where',
    'how',
    'much',
    'many',
    'tell',
    'show',
    'give',
    'list',
    'explain',
    'help',
    'please',
    'guide',
    'guides',
    'form',
    'forms',
    'application',
    'apply',
    'applying',
    'get',
    'make',
    'there',
    'have',
    'has',
    'required',
    'requirement',
    'requirements',
    'info',
    'information',
  };

  static const List<AssistantSuggestion> starterSuggestions = [
    AssistantSuggestion(
      label: 'Passport documents',
      query: 'What documents do I need for a passport?',
      icon: Icons.folder_copy_outlined,
    ),
    AssistantSuggestion(
      label: 'Scholarship eligibility',
      query: 'Who is eligible for a scholarship?',
      icon: Icons.verified_user_outlined,
    ),
    AssistantSuggestion(
      label: 'Tricky bank fields',
      query: 'Explain confusing bank account fields',
      icon: Icons.help_outline_rounded,
    ),
    AssistantSuggestion(
      label: 'Voter ID steps',
      query: 'What are the steps for voter ID registration?',
      icon: Icons.route_outlined,
    ),
    AssistantSuggestion(
      label: 'Insurance claim fees',
      query: 'What are the deadlines and fees for a health insurance claim?',
      icon: Icons.event_outlined,
    ),
    AssistantSuggestion(
      label: 'Government guides',
      query: 'Show government guides',
      icon: Icons.account_balance_outlined,
    ),
  ];

  /// Builds contextual follow-up prompts for a specific verified guide.
  List<AssistantSuggestion> suggestionsForGuide(
    FormGuide guide, {
    AssistantIntent? excluding,
  }) {
    final shortName = _shortTitle(guide.title);
    final candidates = <(AssistantIntent, AssistantSuggestion)>[
      (
        AssistantIntent.documents,
        AssistantSuggestion(
          label: '$shortName documents',
          query: 'What documents do I need for ${guide.title}?',
          icon: Icons.folder_copy_outlined,
        ),
      ),
      (
        AssistantIntent.eligibility,
        AssistantSuggestion(
          label: 'Eligibility',
          query: 'Who is eligible for ${guide.title}?',
          icon: Icons.verified_user_outlined,
        ),
      ),
      (
        AssistantIntent.steps,
        AssistantSuggestion(
          label: 'Step-by-step',
          query: 'What are the steps for ${guide.title}?',
          icon: Icons.route_outlined,
        ),
      ),
      (
        AssistantIntent.fees,
        AssistantSuggestion(
          label: 'Fees & deadlines',
          query: 'What are the fees and deadlines for ${guide.title}?',
          icon: Icons.payments_outlined,
        ),
      ),
      if (guide.sampleFields.isNotEmpty)
        (
          AssistantIntent.sampleFields,
          AssistantSuggestion(
            label: 'Explain fields',
            query: 'Explain tricky fields in ${guide.title}',
            icon: Icons.lightbulb_outline_rounded,
          ),
        ),
      if (guide.officialLinks.isNotEmpty)
        (
          AssistantIntent.links,
          AssistantSuggestion(
            label: 'Official links',
            query: 'Where are the official links for ${guide.title}?',
            icon: Icons.link_rounded,
          ),
        ),
    ];

    return candidates
        .where((entry) => entry.$1 != excluding)
        .take(3)
        .map((entry) => entry.$2)
        .toList(growable: false);
  }

  /// Generates a verified response strictly from [_guides], optionally using
  /// [contextGuide] to resolve short follow-up questions like "What about fees?".
  AssistantReply respond(String rawQuery, {FormGuide? contextGuide}) {
    final query = rawQuery.trim();
    final lower = query.toLowerCase();

    if (query.isEmpty) {
      return _buildHelpReply();
    }

    if (_isGreeting(lower)) {
      return AssistantReply(
        text:
            'Hi! I\'m the Formly Assistant. I answer questions strictly from '
            'Formly\'s ${_guides.length} verified guides—including required '
            'documents, eligibility, fees, deadlines, sample field explanations, '
            'and step-by-step instructions.',
        intent: AssistantIntent.greeting,
        followUpSuggestions: contextGuide != null
            ? suggestionsForGuide(contextGuide)
            : starterSuggestions.take(4).toList(growable: false),
        focusGuide: contextGuide,
      );
    }

    if (_isHelpQuery(lower)) {
      return _buildHelpReply(contextGuide: contextGuide);
    }

    final intent = _detectIntent(lower);
    final categoryMatch = _detectCategory(lower);
    final rankedGuides = _rankGuides(lower);
    final bestMatch = rankedGuides.isNotEmpty ? rankedGuides.first : null;

    // Explicit category browse (e.g., "Show government guides").
    if (categoryMatch != null &&
        (intent == AssistantIntent.categoryBrowse ||
            bestMatch == null ||
            bestMatch.score < 6)) {
      final matching = _guides
          .where((guide) => guide.category == categoryMatch)
          .toList(growable: false);
      final titles = matching
          .map((guide) => '• ${guide.title} (${guide.difficulty})')
          .join('\n');
      return AssistantReply(
        text:
            'Here are the verified ${categoryMatch.label} guides in Formly:\n\n'
            '$titles\n\n'
            'Tap any card below to inspect the guide, or ask me about its '
            'documents, eligibility, fees, or steps.',
        intent: AssistantIntent.categoryBrowse,
        sourceGuides: matching,
        followUpSuggestions: matching.isEmpty
            ? starterSuggestions.take(3).toList(growable: false)
            : suggestionsForGuide(matching.first),
        isVerified: matching.isNotEmpty,
        focusGuide: matching.length == 1 ? matching.first : null,
      );
    }

    // Choose the best matching guide, falling back to the active conversation
    // context only when the user asked a clear follow-up intent.
    final FormGuide? targetGuide;
    if (bestMatch != null && bestMatch.score >= 3) {
      targetGuide = bestMatch.guide;
    } else if (contextGuide != null &&
        intent != AssistantIntent.fallback &&
        intent != AssistantIntent.overview) {
      targetGuide = contextGuide;
    } else {
      targetGuide = null;
    }

    if (targetGuide == null) {
      final suggestions = _suggestClosestGuides(lower);
      final hint = suggestions.isEmpty
          ? 'Try asking about passports, voter ID, scholarships, bank accounts, '
                'resumes, or health insurance claims.'
          : 'Did you mean one of these verified guides? Tap a card below or '
                'ask about its documents, eligibility, fees, or steps.';
      return AssistantReply(
        text:
            'I couldn\'t find a verified Formly guide matching "$query", and I '
            'don\'t guess outside verified guide content.\n\n$hint',
        intent: AssistantIntent.fallback,
        sourceGuides: suggestions,
        followUpSuggestions: starterSuggestions.take(4).toList(growable: false),
      );
    }

    return _buildGuideReply(targetGuide, intent, lower);
  }

  AssistantReply _buildHelpReply({FormGuide? contextGuide}) {
    final topicText = contextGuide == null
        ? 'any of our ${_guides.length} verified guides'
        : contextGuide.title;
    return AssistantReply(
      text:
          'I can help you understand $topicText using verified Formly content:\n\n'
          '• Required documents & checklists\n'
          '• Eligibility criteria\n'
          '• Step-by-step application instructions\n'
          '• Fees, deadlines & official portal links\n'
          '• Plain-language explanations of confusing fields\n\n'
          'Pick a suggestion below or type your question in plain English.',
      intent: AssistantIntent.help,
      followUpSuggestions: contextGuide != null
          ? suggestionsForGuide(contextGuide)
          : starterSuggestions.take(4).toList(growable: false),
      focusGuide: contextGuide,
    );
  }

  AssistantReply _buildGuideReply(
    FormGuide guide,
    AssistantIntent intent,
    String lowerQuery,
  ) {
    final buffer = StringBuffer();
    final wantsBothFeesAndDeadlines =
        _containsAny(lowerQuery, const ['fee', 'fees', 'cost', 'price', 'pay']) &&
        _containsAny(
          lowerQuery,
          const ['deadline', 'deadlines', 'due', 'when', 'time', 'early'],
        );

    switch (intent) {
      case AssistantIntent.documents:
        buffer.writeln('Required documents for ${guide.title}:');
        buffer.writeln();
        for (final doc in guide.checklist) {
          buffer.writeln('• $doc');
        }
        buffer.write(
          '\nTip: Open the guide below to track each item as Ready, Missing, or N/A.',
        );
      case AssistantIntent.eligibility:
        buffer.writeln('Eligibility for ${guide.title}:');
        buffer.writeln();
        if (guide.eligibility.isEmpty) {
          buffer.write(guide.purpose);
        } else {
          for (final item in guide.eligibility) {
            buffer.writeln('• $item');
          }
        }
      case AssistantIntent.fees:
        buffer.writeln('Fees for ${guide.title}:');
        buffer.writeln(guide.feeSummary);
        if (wantsBothFeesAndDeadlines) {
          buffer.writeln('\nDeadlines & timing:');
          buffer.write(guide.deadlineInfo);
        }
      case AssistantIntent.deadlines:
        buffer.writeln('Deadlines & timing for ${guide.title}:');
        buffer.writeln(guide.deadlineInfo);
        if (wantsBothFeesAndDeadlines) {
          buffer.writeln('\nFees:');
          buffer.write(guide.feeSummary);
        }
      case AssistantIntent.steps:
        buffer.writeln('Step-by-step instructions for ${guide.title}:');
        buffer.writeln();
        for (var i = 0; i < guide.keySteps.length; i++) {
          buffer.writeln('${i + 1}. ${guide.keySteps[i]}');
        }
      case AssistantIntent.links:
        buffer.writeln('Official reference links for ${guide.title}:');
        buffer.writeln();
        if (guide.officialLinks.isEmpty) {
          buffer.write(
            'Check the verified guide card below or your local official portal.',
          );
        } else {
          for (final link in guide.officialLinks) {
            buffer.writeln('• ${link.label}: ${link.url}');
            if (link.note != null && link.note!.isNotEmpty) {
              buffer.writeln('  (${link.note})');
            }
          }
        }
      case AssistantIntent.sampleFields:
        final matchedField = _findMatchingSampleField(guide, lowerQuery);
        if (matchedField != null) {
          buffer.writeln(
            'Here is what "${matchedField.fieldLabel}" means on ${guide.title}:',
          );
          buffer.writeln();
          buffer.writeln(matchedField.simpleExplanation);
          buffer.writeln('\nExample (illustrative): ${matchedField.sampleValue}');
          if (matchedField.commonMistake != null) {
            buffer.write('\nWatch out: ${matchedField.commonMistake}');
          }
        } else if (guide.sampleFields.isNotEmpty) {
          buffer.writeln(
            'Illustrative field explanations for ${guide.title}:',
          );
          buffer.writeln();
          for (final field in guide.sampleFields) {
            buffer.writeln('• ${field.fieldLabel}: ${field.simpleExplanation}');
            buffer.writeln('  Example: ${field.sampleValue}');
          }
        } else {
          buffer.write(
            '${guide.title} does not list separate sample fields yet. '
            'Purpose: ${guide.purpose}',
          );
        }
      case AssistantIntent.overview:
      case AssistantIntent.categoryBrowse:
      case AssistantIntent.greeting:
      case AssistantIntent.help:
      case AssistantIntent.fallback:
        buffer.writeln('${guide.title} (${guide.category.label}):');
        buffer.writeln();
        if (guide.purpose.isNotEmpty) {
          buffer.writeln(guide.purpose);
          buffer.writeln();
        }
        buffer.writeln('Key documents: ${guide.checklist.length} items');
        buffer.writeln('Steps: ${guide.keySteps.length} • ${guide.readMinutes} min read');
        buffer.write('Timing: ${guide.deadlineInfo}');
    }

    return AssistantReply(
      text: buffer.toString().trim(),
      intent: intent,
      sourceGuides: [guide],
      followUpSuggestions: suggestionsForGuide(guide, excluding: intent),
      isVerified: true,
      focusGuide: guide,
    );
  }

  SampleFieldExplanation? _findMatchingSampleField(
    FormGuide guide,
    String lowerQuery,
  ) {
    final tokens = _tokenize(lowerQuery);
    SampleFieldExplanation? best;
    var bestScore = 0;

    for (final field in guide.sampleFields) {
      final labelLower = field.fieldLabel.toLowerCase();
      var score = 0;
      if (lowerQuery.contains(labelLower)) score += 6;
      for (final token in tokens) {
        if (labelLower.contains(token)) score += 3;
        if (field.simpleExplanation.toLowerCase().contains(token)) score += 1;
      }
      if (score > bestScore) {
        bestScore = score;
        best = field;
      }
    }
    return bestScore >= 3 ? best : null;
  }

  bool _isGreeting(String lower) {
    final cleaned = lower.replaceAll(RegExp(r'[^a-z\s]'), '').trim();
    const greetings = {
      'hi',
      'hello',
      'hey',
      'hiya',
      'good morning',
      'good afternoon',
      'good evening',
      'namaste',
      'thanks',
      'thank you',
    };
    return greetings.contains(cleaned);
  }

  bool _isHelpQuery(String lower) {
    return _containsAny(lower, const [
      'what can you do',
      'how can you help',
      'who are you',
      'help me',
      'commands',
      'examples',
    ]);
  }

  AssistantIntent _detectIntent(String lower) {
    if (_containsAny(lower, const [
      'document',
      'documents',
      'doc',
      'docs',
      'checklist',
      'paper',
      'papers',
      'proof',
      'proofs',
      'upload',
      'bring',
      'attach',
    ])) {
      return AssistantIntent.documents;
    }
    if (_containsAny(lower, const [
      'eligible',
      'eligibility',
      'qualify',
      'qualified',
      'criteria',
      'who can',
      'minor',
      'age',
    ])) {
      return AssistantIntent.eligibility;
    }
    if (_containsAny(lower, const [
      'fee',
      'fees',
      'cost',
      'charge',
      'charges',
      'price',
      'payment',
      'free',
    ])) {
      return AssistantIntent.fees;
    }
    if (_containsAny(lower, const [
      'deadline',
      'deadlines',
      'due',
      'expiry',
      'expire',
      'processing time',
      'how long',
      'how early',
      'when should',
    ])) {
      return AssistantIntent.deadlines;
    }
    if (_containsAny(lower, const [
      'step',
      'steps',
      'procedure',
      'process',
      'how do i',
      'how to',
      'walkthrough',
      'instruction',
      'instructions',
    ])) {
      return AssistantIntent.steps;
    }
    if (_containsAny(lower, const [
      'link',
      'links',
      'website',
      'portal',
      'official url',
      'url',
      'where to apply',
    ])) {
      return AssistantIntent.links;
    }
    if (_containsAny(lower, const [
      'field',
      'fields',
      'sample',
      'example',
      'confusing',
      'tricky',
      'meaning',
      'what does',
      'surname',
      'nominee',
      'income',
      'member id',
      'group number',
      'given name',
    ])) {
      return AssistantIntent.sampleFields;
    }
    if (_detectCategory(lower) != null &&
        _containsAny(lower, const ['show', 'list', 'browse', 'all', 'guides'])) {
      return AssistantIntent.categoryBrowse;
    }
    return AssistantIntent.overview;
  }

  GuideCategory? _detectCategory(String lower) {
    for (final category in GuideCategory.values) {
      final label = category.label.toLowerCase();
      if (lower.contains(label)) return category;
      final firstWord = label.split(' ').first;
      if (firstWord.length >= 5 && lower.contains(firstWord)) {
        return category;
      }
    }
    return null;
  }

  List<({FormGuide guide, int score})> _rankGuides(String lowerQuery) {
    final tokens = _tokenize(lowerQuery);
    final scored = <({FormGuide guide, int score})>[];

    for (final guide in _guides) {
      var score = 0;
      final titleLower = guide.title.toLowerCase();
      final subtitleLower = guide.subtitle.toLowerCase();
      final purposeLower = guide.purpose.toLowerCase();
      final categoryLower = guide.category.label.toLowerCase();
      final keywordsLower = guide.keywords
          .map((k) => k.toLowerCase())
          .toList(growable: false);

      if (lowerQuery.contains(titleLower)) score += 12;

      for (final keyword in keywordsLower) {
        if (keyword.length >= 3 && lowerQuery.contains(keyword)) {
          score += 5;
        }
      }

      for (final token in tokens) {
        if (titleLower.contains(token)) score += 4;
        if (keywordsLower.any((k) => k == token || k.contains(token))) {
          score += 4;
        }
        if (categoryLower.contains(token)) score += 2;
        if (guide.sampleFields.any(
          (f) => f.fieldLabel.toLowerCase().contains(token),
        )) {
          score += 4;
        }
        if (subtitleLower.contains(token)) score += 2;
        if (purposeLower.contains(token)) score += 1;
        if (guide.checklist.any((d) => d.toLowerCase().contains(token))) {
          score += 1;
        }
      }

      if (score > 0) {
        scored.add((guide: guide, score: score));
      }
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.guide.popularityScore.compareTo(a.guide.popularityScore);
    });
    return scored;
  }

  List<FormGuide> _suggestClosestGuides(String lowerQuery) {
    final ranked = _rankGuides(lowerQuery);
    if (ranked.isNotEmpty) {
      return ranked.take(2).map((entry) => entry.guide).toList(growable: false);
    }
    final popular = List<FormGuide>.of(_guides)
      ..sort((a, b) => b.popularityScore.compareTo(a.popularityScore));
    return popular.take(2).toList(growable: false);
  }

  Set<String> _tokenize(String lower) {
    final parts = lower.split(RegExp(r'[^a-z0-9]+'));
    return {
      for (final part in parts)
        if (part.length >= 2 && !_stopWords.contains(part)) part,
    };
  }

  bool _containsAny(String text, List<String> terms) {
    return terms.any(text.contains);
  }

  String _shortTitle(String title) {
    final cleaned = title
        .replaceAll(' Application Guide', '')
        .replaceAll(' Guide', '')
        .replaceAll(' Form', '');
    final words = cleaned.split(' ');
    return words.length > 2 ? words.take(2).join(' ') : cleaned;
  }
}
