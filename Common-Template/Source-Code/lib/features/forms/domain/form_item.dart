import 'package:flutter/material.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Lifecycle status of a form inside Formly.
enum FormStatus {
  draft('Draft', Icons.edit_note_rounded),
  active('Active', Icons.check_circle_rounded),
  archived('Archived', Icons.inventory_2_rounded);

  const FormStatus(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Resolves the accessible foreground/background tone pair for the current theme.
  SemanticTone toneFor(FormlyPalette palette) {
    return switch (this) {
      FormStatus.draft => palette.warning,
      FormStatus.active => palette.success,
      FormStatus.archived => palette.neutral,
    };
  }
}

/// Immutable domain model representing a form template/workspace item.
class FormItem {
  const FormItem({
    required this.id,
    required this.title,
    required this.description,
    required this.fieldCount,
    required this.responseCount,
    required this.status,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final int fieldCount;
  final int responseCount;
  final FormStatus status;
  final DateTime updatedAt;

  FormItem copyWith({
    String? id,
    String? title,
    String? description,
    int? fieldCount,
    int? responseCount,
    FormStatus? status,
    DateTime? updatedAt,
  }) {
    return FormItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      fieldCount: fieldCount ?? this.fieldCount,
      responseCount: responseCount ?? this.responseCount,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
