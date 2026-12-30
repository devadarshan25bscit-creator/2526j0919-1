import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/explore/domain/explore_models.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Opens a polished bottom sheet letting the user pick a [GuideSortOption].
Future<GuideSortOption?> showExploreSortSheet({
  required BuildContext context,
  required GuideSortOption currentOption,
}) {
  return showModalBottomSheet<GuideSortOption>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final palette = FormlyPalette.of(sheetContext);

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSectionHeader(
                title: 'Sort guides by',
                subtitle: 'Choose how Explore orders the list',
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final option in GuideSortOption.values) ...[
                Builder(
                  builder: (context) {
                    final selected = option == currentOption;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      tileColor: selected
                          ? theme.colorScheme.primaryContainer
                          : null,
                      leading: AppIconBadge(
                        icon: option.icon,
                        size: 36,
                        iconSize: 18,
                        borderRadius: AppSpacing.radiusSm,
                        color: selected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.primary,
                        backgroundColor: selected
                            ? theme.colorScheme.primary
                            : palette.surfaceMuted,
                      ),
                      title: Text(
                        option.label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: selected
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      trailing: selected
                          ? Icon(
                              Icons.check_rounded,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option),
                    );
                  },
                ),
                const SizedBox(height: 4),
              ],
            ],
          ),
        ),
      );
    },
  );
}
