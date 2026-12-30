import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/status_badge.dart';

/// Displays a single [FormItem] using Formly's rounded card, icon badge,
/// accessible status pill, and subtle elevation shadow.
class FormItemCard extends StatelessWidget {
  const FormItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final FormItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);
    final tone = item.status.toneFor(palette);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: item.status.icon,
                color: tone.foreground,
                backgroundColor: tone.background,
                size: 42,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Updated ${_formatRelativeTime(item.updatedAt)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusBadge(
                label: item.status.label,
                color: tone.foreground,
                backgroundColor: tone.background,
                showDot: true,
              ),
              PopupMenuButton<String>(
                tooltip: 'Form actions',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: palette.textTertiary,
                  size: AppSpacing.iconMd,
                ),
                onSelected: (value) {
                  if (value == 'edit') onTap();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: AppSpacing.xs),
                        Text('Edit form'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18),
                        SizedBox(width: AppSpacing.xs),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.description,
              style: textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.sm + 2),
          Divider(color: palette.border),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _MetadataChip(
                icon: Icons.view_agenda_outlined,
                label: '${item.fieldCount} fields',
                color: colorScheme.primary,
                backgroundColor: colorScheme.primaryContainer,
              ),
              const SizedBox(width: AppSpacing.xs),
              _MetadataChip(
                icon: Icons.inbox_outlined,
                label: '${item.responseCount} responses',
                color: colorScheme.secondary,
                backgroundColor: colorScheme.secondaryContainer,
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_rounded,
                size: AppSpacing.iconSm,
                color: colorScheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatRelativeTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
