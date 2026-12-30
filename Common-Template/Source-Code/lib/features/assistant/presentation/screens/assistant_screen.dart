import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/assistant/domain/assistant_models.dart';
import 'package:formly/features/assistant/presentation/controllers/assistant_controller.dart';
import 'package:formly/features/dashboard/domain/guide_models.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';

/// Conversational assistant screen answering questions strictly from Formly's
/// verified guide library with source citations and suggested prompts.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({
    super.key,
    this.initialGuide,
  });

  final FormGuide? initialGuide;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  AssistantController? _assistant;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_assistant == null) {
      final guides = AppScope.of(context).dashboardController.allGuides;
      _assistant = AssistantController(
        guides: guides,
        initialGuide: widget.initialGuide,
      )..addListener(_scrollToBottom);
    }
  }

  @override
  void dispose() {
    _assistant?.removeListener(_scrollToBottom);
    _assistant?.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _submit(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _inputController.clear();
    _assistant?.sendMessage(trimmed);
  }

  void _openGuide(FormGuide guide) {
    AppScope.of(context).dashboardController.markGuideViewed(guide.id);
    Navigator.of(context).pushNamed(
      AppRouter.guideDetail,
      arguments: guide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _assistant!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final focusGuide = controller.focusGuide;
        final messages = controller.messages;

        return AppScaffold(
          title: 'Formly Assistant',
          padding: EdgeInsets.zero,
          actions: [
            IconButton(
              tooltip: 'Clear conversation',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: controller.hasUserMessage
                  ? () => controller.clearConversation(
                      keepFocusGuide: widget.initialGuide,
                    )
                  : null,
            ),
          ],
          body: Column(
            children: [
              // Verified guide context bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  border: Border(
                    bottom: BorderSide(color: palette.border),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: palette.success.foreground,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        focusGuide == null
                            ? 'Answers grounded in verified Formly guides'
                            : 'Context: ${focusGuide.title}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (focusGuide != null)
                      InkWell(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        onTap: () => controller.setFocusGuide(null),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            'Clear',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Message thread
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: messages.length + (controller.isThinking ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    if (controller.isThinking && index == messages.length) {
                      return const _TypingBubble();
                    }
                    final message = messages[index];
                    final isLatestAssistant =
                        message.role == AssistantRole.assistant &&
                        index == messages.length - 1 &&
                        !controller.isThinking;
                    return _MessageBubble(
                      message: message,
                      showSuggestions: isLatestAssistant,
                      onOpenGuide: _openGuide,
                      onSelectSuggestion: _submit,
                    );
                  },
                ),
              ),

              // Bottom message composer
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(top: BorderSide(color: palette.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _submit,
                          minLines: 1,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Ask about documents, fees, steps...',
                            filled: true,
                            fillColor: palette.surfaceMuted,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              borderSide: BorderSide(color: palette.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              borderSide: BorderSide(color: palette.border),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.filled(
                        tooltip: 'Send question',
                        onPressed: controller.isThinking
                            ? null
                            : () => _submit(_inputController.text),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.showSuggestions,
    required this.onOpenGuide,
    required this.onSelectSuggestion,
  });

  final AssistantMessage message;
  final bool showSuggestions;
  final ValueChanged<FormGuide> onOpenGuide;
  final ValueChanged<String> onSelectSuggestion;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final isUser = message.role == AssistantRole.user;

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSpacing.radiusLg),
                topRight: Radius.circular(AppSpacing.radiusLg),
                bottomLeft: Radius.circular(AppSpacing.radiusLg),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              message.text,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIconBadge(
              icon: Icons.auto_awesome_rounded,
              color: colorScheme.primary,
              backgroundColor: colorScheme.primaryContainer,
              size: 34,
              iconSize: 18,
              borderRadius: AppSpacing.radiusSm,
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(AppSpacing.radiusLg),
                    bottomLeft: Radius.circular(AppSpacing.radiusLg),
                    bottomRight: Radius.circular(AppSpacing.radiusLg),
                  ),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        height: 1.4,
                      ),
                    ),
                    if (message.isVerified) ...[
                      const SizedBox(height: AppSpacing.xs + 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: palette.success.foreground,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Verified guide content',
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.success.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        if (message.sourceGuides.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs + 2),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Column(
              children: [
                for (final guide in message.sourceGuides) ...[
                  _SourceGuideCard(
                    guide: guide,
                    onTap: () => onOpenGuide(guide),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ],
        if (showSuggestions && message.followUpSuggestions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final suggestion in message.followUpSuggestions)
                  ActionChip(
                    avatar: Icon(suggestion.icon, size: 16),
                    label: Text(suggestion.label),
                    onPressed: () => onSelectSuggestion(suggestion.query),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SourceGuideCard extends StatelessWidget {
  const _SourceGuideCard({
    required this.guide,
    required this.onTap,
  });

  final FormGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tone = guide.category.toneFor(palette, isDark: isDark);

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              AppIconBadge(
                icon: guide.category.icon,
                color: tone.foreground,
                backgroundColor: tone.background,
                size: 34,
                iconSize: 17,
                borderRadius: AppSpacing.radiusSm,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${guide.category.label} • ${guide.checklist.length} docs • ${guide.keySteps.length} steps',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: palette.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return Row(
      children: [
        AppIconBadge(
          icon: Icons.auto_awesome_rounded,
          color: colorScheme.primary,
          backgroundColor: colorScheme.primaryContainer,
          size: 34,
          iconSize: 18,
          borderRadius: AppSpacing.radiusSm,
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                'Checking verified guides...',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
