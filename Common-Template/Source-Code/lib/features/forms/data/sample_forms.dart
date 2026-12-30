import 'package:formly/features/forms/domain/form_item.dart';

/// Seed forms shown on first launch so the Formly workspace is immediately useful.
List<FormItem> buildSampleForms() {
  final now = DateTime.now();
  return [
    FormItem(
      id: 'form-1',
      title: 'Customer Feedback',
      description: 'Collect post-purchase satisfaction ratings and suggestions.',
      fieldCount: 6,
      responseCount: 48,
      status: FormStatus.active,
      updatedAt: now.subtract(const Duration(hours: 2)),
    ),
    FormItem(
      id: 'form-2',
      title: 'Event Registration',
      description: 'Attendee sign-up with dietary preferences and session picks.',
      fieldCount: 9,
      responseCount: 112,
      status: FormStatus.active,
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    FormItem(
      id: 'form-3',
      title: 'Team Onboarding Survey',
      description: 'Quick check-in form for new hires during their first week.',
      fieldCount: 5,
      responseCount: 0,
      status: FormStatus.draft,
      updatedAt: now.subtract(const Duration(days: 3)),
    ),
  ];
}
