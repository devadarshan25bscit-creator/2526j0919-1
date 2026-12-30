import 'package:flutter/material.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';

/// Responsive scaffold shell that handles safe areas and max readable width.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    required this.body,
    this.floatingActionButton,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget body;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (title != null || titleWidget != null)
          ? AppBar(
              title: titleWidget ?? Text(title!),
              actions: actions,
            )
          : null,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: Padding(
              padding: padding,
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
