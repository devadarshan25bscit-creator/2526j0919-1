import 'package:flutter/widgets.dart';
import 'package:formly/core/constants/app_spacing.dart';

/// Screen size buckets supporting responsive mobile, tablet, and desktop layouts.
enum LayoutSize { compact, medium, expanded }

/// Responsive layout helpers for spacing, column counts, and readable widths.
abstract final class ResponsiveLayout {
  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 900;

  static LayoutSize sizeForWidth(double width) {
    if (width >= expandedBreakpoint) return LayoutSize.expanded;
    if (width >= mediumBreakpoint) return LayoutSize.medium;
    return LayoutSize.compact;
  }

  static LayoutSize sizeOf(BuildContext context) {
    return sizeForWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isCompact(BuildContext context) =>
      sizeOf(context) == LayoutSize.compact;

  static bool isWide(BuildContext context) =>
      sizeOf(context) != LayoutSize.compact;

  /// Horizontal page padding that breathes comfortably on larger viewports.
  static double horizontalPaddingForWidth(double width) {
    return switch (sizeForWidth(width)) {
      LayoutSize.compact => AppSpacing.md,
      LayoutSize.medium => AppSpacing.lg,
      LayoutSize.expanded => AppSpacing.xl,
    };
  }

  static double horizontalPaddingOf(BuildContext context) {
    return horizontalPaddingForWidth(MediaQuery.sizeOf(context).width);
  }

  /// Suggested card grid columns for category/guide grids across breakpoints.
  static int gridColumnsForWidth(double width) {
    return switch (sizeForWidth(width)) {
      LayoutSize.compact => 2,
      LayoutSize.medium => 3,
      LayoutSize.expanded => 4,
    };
  }
}
