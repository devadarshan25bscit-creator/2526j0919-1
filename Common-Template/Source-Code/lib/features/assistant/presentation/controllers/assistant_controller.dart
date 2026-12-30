import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:formly/features/assistant/data/formly_assistant_engine.dart';
import 'package:formly/features/assistant/domain/assistant_models.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Manages the conversational state for the verified Formly Assistant.
class AssistantController extends ChangeNotifier {
  AssistantController({
    required List<FormGuide> guides,
    this.responseDelay = const Duration(milliseconds: 220),
    FormGuide? initialGuide,
  }) : _engine = FormlyAssistantEngine(guides),
       _focusGuide = initialGuide {
    _seedWelcomeMessage();
  }

  final FormlyAssistantEngine _engine;
  final Duration responseDelay;
  final List<AssistantMessage> _messages = [];

  FormGuide? _focusGuide;
  bool _isThinking = false;
  Timer? _pendingTimer;
  int _nextId = 1;

  List<AssistantMessage> get messages => List.unmodifiable(_messages);
  FormGuide? get focusGuide => _focusGuide;
  bool get isThinking => _isThinking;

  bool get hasUserMessage =>
      _messages.any((message) => message.role == AssistantRole.user);

  List<AssistantSuggestion> get starterSuggestions => _focusGuide == null
      ? FormlyAssistantEngine.starterSuggestions
      : _engine.suggestionsForGuide(_focusGuide!);

  void _seedWelcomeMessage() {
    final guide = _focusGuide;
    final welcomeText = guide == null
        ? 'Hi! I\'m your Formly Assistant. Ask me anything about documents, '
              'eligibility, fees, deadlines, steps, or tricky fields—every '
              'answer comes directly from Formly\'s verified guides.'
        : 'I\'m ready to help with ${guide.title}! Ask about required '
              'documents, eligibility, fees, deadlines, official links, or '
              'confusing fields.';
    _messages.add(
      AssistantMessage(
        id: _makeId(),
        role: AssistantRole.assistant,
        text: welcomeText,
        timestamp: DateTime.now(),
        sourceGuides: guide == null ? const [] : [guide],
        followUpSuggestions: starterSuggestions,
        isVerified: true,
      ),
    );
  }

  void setFocusGuide(FormGuide? guide) {
    _focusGuide = guide;
    notifyListeners();
  }

  void sendMessage(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || _isThinking) return;

    _messages.add(
      AssistantMessage(
        id: _makeId(),
        role: AssistantRole.user,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    );

    if (responseDelay == Duration.zero) {
      _appendReply(trimmed);
      return;
    }

    _isThinking = true;
    notifyListeners();
    _pendingTimer?.cancel();
    _pendingTimer = Timer(responseDelay, () {
      _isThinking = false;
      _appendReply(trimmed);
    });
  }

  void _appendReply(String query) {
    final reply = _engine.respond(query, contextGuide: _focusGuide);
    if (reply.focusGuide != null) {
      _focusGuide = reply.focusGuide;
    }
    _messages.add(
      AssistantMessage(
        id: _makeId(),
        role: AssistantRole.assistant,
        text: reply.text,
        timestamp: DateTime.now(),
        sourceGuides: reply.sourceGuides,
        followUpSuggestions: reply.followUpSuggestions,
        isVerified: reply.isVerified,
      ),
    );
    notifyListeners();
  }

  void clearConversation({FormGuide? keepFocusGuide}) {
    _pendingTimer?.cancel();
    _isThinking = false;
    _focusGuide = keepFocusGuide;
    _messages.clear();
    _seedWelcomeMessage();
    notifyListeners();
  }

  String _makeId() => 'msg-${_nextId++}';

  @override
  void dispose() {
    _pendingTimer?.cancel();
    super.dispose();
  }
}
