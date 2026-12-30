import 'package:flutter/material.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Core quiz topics covering forms, eligibility, documents, and procedures.
enum QuizTopic {
  forms(
    'Forms',
    'Purpose, statuses & confusing field terms',
    Icons.description_outlined,
  ),
  eligibility(
    'Eligibility',
    'Who qualifies & common conditions',
    Icons.verified_user_outlined,
  ),
  documents(
    'Documents',
    'Required proofs, photos & formats',
    Icons.folder_copy_outlined,
  ),
  procedures(
    'Procedures',
    'Application steps, fees & tracking',
    Icons.route_outlined,
  );

  const QuizTopic(this.label, this.description, this.icon);

  final String label;
  final String description;
  final IconData icon;

  SemanticTone toneFor(FormlyPalette palette, {bool isDark = false}) {
    return switch (this) {
      QuizTopic.forms => SemanticTone(
        foreground: isDark ? AppColors.indigo300 : AppColors.indigo700,
        background: isDark ? const Color(0xFF252E5B) : AppColors.indigo50,
      ),
      QuizTopic.eligibility => palette.success,
      QuizTopic.documents => palette.warning,
      QuizTopic.procedures => palette.info,
    };
  }
}

/// Immutable multiple-choice question for Formly's interactive quizzes.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final QuizTopic topic;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// 16 curated multiple-choice questions (4 per topic).
const List<QuizQuestion> formlyQuizQuestions = [
  // ── Forms (4) ────────────────────────────────────────────────────
  QuizQuestion(
    id: 'f1',
    topic: QuizTopic.forms,
    prompt: 'What does a "Draft" status pill mean in Formly?',
    options: [
      'The form is permanently deleted',
      'The form is still being prepared',
      'The form has expired and closed',
      'The form is locked by an admin',
    ],
    correctIndex: 1,
    explanation:
        'Draft forms are works in progress—switch the status to Active when ready to collect responses.',
  ),
  QuizQuestion(
    id: 'f2',
    topic: QuizTopic.forms,
    prompt: 'When a form asks for "Net Monthly Income", what should you enter?',
    options: [
      'Your yearly income before tax',
      'Take-home pay after taxes and deductions',
      'Your highest bonus month only',
      'Estimated savings balance',
    ],
    correctIndex: 1,
    explanation:
        'Net income means what actually lands in your bank account after mandatory tax and payroll deductions.',
  ),
  QuizQuestion(
    id: 'f3',
    topic: QuizTopic.forms,
    prompt: 'What is a "Nominee" or "Beneficiary" field on a bank form?',
    options: [
      'The branch manager handling your account',
      'A trusted person designated for account funds',
      'Your current landlord',
      'A mandatory second bank account',
    ],
    correctIndex: 1,
    explanation:
        'Adding a nominee ensures your bank records remain complete and clear according to account terms.',
  ),
  QuizQuestion(
    id: 'f4',
    topic: QuizTopic.forms,
    prompt: 'How do Member ID and Group Number differ on insurance forms?',
    options: [
      'They are always the exact same code',
      'Member ID identifies you; Group Number identifies the plan/employer',
      'Group Number is your street address',
      'Member ID is only for doctors',
    ],
    correctIndex: 1,
    explanation:
        'Member ID is unique to you, whereas Group Number ties your coverage to your organization or policy group.',
  ),

  // ── Eligibility (4) ──────────────────────────────────────────────
  QuizQuestion(
    id: 'e1',
    topic: QuizTopic.eligibility,
    prompt: 'Who typically needs parental consent for a passport application?',
    options: [
      'All first-time adult applicants',
      'Minor applicants under the legal adult age',
      'Anyone renewing after 10 years',
      'Only students applying for visas',
    ],
    correctIndex: 1,
    explanation:
        'Passport applications for minors require consent and verified ID proof from parents or legal guardians.',
  ),
  QuizQuestion(
    id: 'e2',
    topic: QuizTopic.eligibility,
    prompt: 'Which requirement applies to most need-based scholarships?',
    options: [
      'Owning a commercial business',
      'Demonstrating enrollment and financial need before the cutoff',
      'Applying after graduation',
      'Paying a guaranteed award fee',
    ],
    correctIndex: 1,
    explanation:
        'Need-based aid checks active enrollment, program rules, and verified household income prior to the deadline.',
  ),
  QuizQuestion(
    id: 'e3',
    topic: QuizTopic.eligibility,
    prompt: 'To register as a voter in a local constituency, you must:',
    options: [
      'Be registered in three districts at once',
      'Meet the legal voting age and reside in that constituency',
      'Own a vehicle registered in the city',
      'Have a passport ready',
    ],
    correctIndex: 1,
    explanation:
        'Electoral rolls require legal voting age, citizenship, and active residence in the chosen constituency.',
  ),
  QuizQuestion(
    id: 'e4',
    topic: QuizTopic.eligibility,
    prompt: 'When is a health insurance claim eligible for reimbursement?',
    options: [
      'When treatment occurred under an active policy covering the service',
      'Only after the policy expires',
      'Even if submitted without any policy record',
      'Only for cosmetic upgrades not covered in the plan',
    ],
    correctIndex: 0,
    explanation:
        'The policy must be active on the treatment date and cover the service under its stated benefits.',
  ),

  // ── Documents (4) ────────────────────────────────────────────────
  QuizQuestion(
    id: 'd1',
    topic: QuizTopic.documents,
    prompt: 'When filling a passport form, how should your full name appear?',
    options: [
      'A casual nickname you use with friends',
      'Exactly as printed on your official ID',
      'First name only in lowercase letters',
      'Abbreviated to initials only',
    ],
    correctIndex: 1,
    explanation:
        'Official names must match your government ID character-for-character to avoid verification delays.',
  ),
  QuizQuestion(
    id: 'd2',
    topic: QuizTopic.documents,
    prompt: 'Which attachment is best for a health insurance claim?',
    options: [
      'A blank prescription sheet',
      'An itemized clinic invoice with policy ID and receipts',
      'A credit card slip showing only one total',
      'A handwritten note with no dates',
    ],
    correctIndex: 1,
    explanation:
        'Itemized bills break down every service and date so insurers can review and process claims accurately.',
  ),
  QuizQuestion(
    id: 'd3',
    topic: QuizTopic.documents,
    prompt: 'What address proof should you avoid for voter registration?',
    options: [
      'Current residential utility bill',
      'A mailing-only P.O. box',
      'Signed residential lease agreement',
      'Official government ID showing your address',
    ],
    correctIndex: 1,
    explanation:
        'Voter registration requires a physical residential address where you live, not a mailing-only P.O. box.',
  ),
  QuizQuestion(
    id: 'd4',
    topic: QuizTopic.documents,
    prompt: 'When uploading certificates online, what helps prevent rejection?',
    options: [
      'Cropping out official stamps and headers',
      'Using blurry low-light screenshots',
      'Uploading crisp, legible PDFs within size limits',
      'Submitting password-locked files without sharing access',
    ],
    correctIndex: 2,
    explanation:
        'Clear, complete, unlocked scans within the portal’s file-size limit speed up manual and automated checks.',
  ),

  // ── Procedures (4) ───────────────────────────────────────────────
  QuizQuestion(
    id: 'p1',
    topic: QuizTopic.procedures,
    prompt: 'What should you ALWAYS save right after submitting an application?',
    options: [
      'Nothing—close the browser immediately',
      'Your confirmation or reference tracking number',
      'Only the homepage URL',
      'An empty draft copy',
    ],
    correctIndex: 1,
    explanation:
        'Your reference ID lets you check processing status, verify submission, and follow up if questions arise.',
  ),
  QuizQuestion(
    id: 'p2',
    topic: QuizTopic.procedures,
    prompt: 'What is a red flag when applying for jobs or scholarships?',
    options: [
      'A clear application deadline',
      'Asking applicants to pay a guaranteed-award or job fee',
      'Listing official contact emails',
      'Providing an eligibility checklist',
    ],
    correctIndex: 1,
    explanation:
        'Legitimate employers and official scholarship programs do not charge applicants for guaranteed selection.',
  ),
  QuizQuestion(
    id: 'p3',
    topic: QuizTopic.procedures,
    prompt: 'How early should you apply for a passport before planned travel?',
    options: [
      'The morning of your flight',
      'At least 8–12 weeks in advance',
      'After arriving at the airport',
      'No lead time is ever needed',
    ],
    correctIndex: 1,
    explanation:
        'Processing and mail delivery take weeks; applying early avoids costly rush fees or missed travel.',
  ),
  QuizQuestion(
    id: 'p4',
    topic: QuizTopic.procedures,
    prompt: 'Before leaving a rented apartment, how should you give notice?',
    options: [
      'Move out quietly with no message',
      'Send written notice matching your lease notice window',
      'Assume your deposit automatically covers rent',
      'Only tell a neighbor verbally',
    ],
    correctIndex: 1,
    explanation:
        'Written notice inside the lease window protects you from unexpected renewal charges and deposit disputes.',
  ),
];
