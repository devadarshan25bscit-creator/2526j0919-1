/// Immutable multiple-choice question for Formly's knowledge quiz.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Curated quiz helping users practice reading and completing everyday forms.
const List<QuizQuestion> formlyQuizQuestions = [
  QuizQuestion(
    id: 'q1',
    prompt: 'When filling a passport form, how should your full name appear?',
    options: [
      'A casual nickname you use with friends',
      'Exactly as printed on your official ID',
      'First name only in lowercase letters',
    ],
    correctIndex: 1,
    explanation:
        'Official names must match your government ID character-for-character to avoid verification delays.',
  ),
  QuizQuestion(
    id: 'q2',
    prompt: 'Before submitting a health insurance claim, what helps most?',
    options: [
      'Leaving dates of service blank',
      'Attaching an itemized bill and policy ID',
      'Deleting your copy immediately',
    ],
    correctIndex: 1,
    explanation:
        'Itemized invoices paired with your member ID allow insurers to review and approve claims smoothly.',
  ),
  QuizQuestion(
    id: 'q3',
    prompt: 'What does a "Draft" status pill mean in Formly?',
    options: [
      'The form is permanently deleted',
      'The form is still being prepared',
      'The form has expired and closed',
    ],
    correctIndex: 1,
    explanation:
        'Draft forms are works in progress—switch the status to Active when ready to collect responses.',
  ),
  QuizQuestion(
    id: 'q4',
    prompt: 'Why should you add a nominee on a bank account form?',
    options: [
      'To keep account records complete for the future',
      'It is only required for student accounts',
      'It lowers the monthly interest rate',
    ],
    correctIndex: 0,
    explanation:
        'Recording a nominee ensures your bank knows whom to contact according to account terms.',
  ),
];
