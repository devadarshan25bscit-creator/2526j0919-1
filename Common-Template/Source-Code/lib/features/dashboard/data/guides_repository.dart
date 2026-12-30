import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Contract for loading and tracking Formly guides.
abstract interface class GuidesRepository {
  List<FormGuide> fetchAll();
  void markViewed(String guideId, DateTime timestamp);
}

/// Seeded in-memory [GuidesRepository] providing curated guides out of the box.
class InMemoryGuidesRepository implements GuidesRepository {
  InMemoryGuidesRepository({List<FormGuide>? initialGuides})
    : _guides = List<FormGuide>.of(initialGuides ?? _buildSeedGuides());

  final List<FormGuide> _guides;

  @override
  List<FormGuide> fetchAll() => List.unmodifiable(_guides);

  @override
  void markViewed(String guideId, DateTime timestamp) {
    final index = _guides.indexWhere((guide) => guide.id == guideId);
    if (index < 0) return;
    _guides[index] = _guides[index].copyWith(lastViewedAt: timestamp);
  }

  static List<FormGuide> _buildSeedGuides() {
    final now = DateTime.now();
    return [
      FormGuide(
        id: 'guide-tax',
        title: 'Tax Return Forms Made Simple',
        subtitle: 'Plain-English walkthrough of income, deductions, and filing sections.',
        category: GuideCategory.tax,
        readMinutes: 5,
        difficulty: 'Beginner',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(minutes: 42)),
        checklist: const [
          'Government photo ID and tax number',
          'Annual income statement or payslips',
          'Bank account details for refunds',
        ],
        keySteps: const [
          'Match your personal details exactly with your official ID.',
          'Enter total earnings before reviewing eligible deductions.',
          'Double-check bank routing details before final submission.',
        ],
      ),
      FormGuide(
        id: 'guide-passport',
        title: 'Passport Application Guide',
        subtitle: 'Avoid common delays on renewal, photo rules, and address proofs.',
        category: GuideCategory.identity,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(hours: 3)),
        checklist: const [
          'Proof of citizenship or birth certificate',
          'Recent compliant passport photo',
          'Valid proof of current residential address',
        ],
        keySteps: const [
          'Select new application or renewal based on expiry date.',
          'Fill name fields in uppercase exactly as shown on documents.',
          'Keep your reference number after submitting your appointment.',
        ],
      ),
      const FormGuide(
        id: 'guide-scholarship',
        title: 'Scholarship & Aid Application',
        subtitle: 'Organize academic transcripts, family details, and essay prompts.',
        category: GuideCategory.education,
        readMinutes: 6,
        difficulty: 'Intermediate',
        isFeatured: true,
        checklist: [
          'Latest academic transcripts',
          'Proof of enrollment or admission letter',
          'Income verification documents (if need-based)',
        ],
        keySteps: [
          'Review eligibility rules and deadlines before starting.',
          'Draft short-answer responses separately and proofread.',
          'Verify all attachments are legible PDF or image files.',
        ],
      ),
      FormGuide(
        id: 'guide-health',
        title: 'Health Insurance Claim Checklist',
        subtitle: 'How to fill policy numbers, itemized bills, and reimbursement forms.',
        category: GuideCategory.healthcare,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(days: 1)),
        checklist: const [
          'Insurance policy card and member ID',
          'Itemized hospital or clinic invoice',
          'Doctor prescription or discharge summary',
        ],
        keySteps: const [
          'Confirm policy holder and patient details are both filled.',
          'List dates of service clearly alongside invoice totals.',
          'Save a copy of the completed form for tracking follow-ups.',
        ],
      ),
      const FormGuide(
        id: 'guide-bank',
        title: 'Opening a Bank Account',
        subtitle: 'Understand KYC fields, nominee sections, and account types.',
        category: GuideCategory.banking,
        readMinutes: 3,
        difficulty: 'Easy',
        isFeatured: false,
        checklist: [
          'Primary identity document',
          'Proof of residential address',
          'Nominee full name and relationship',
        ],
        keySteps: [
          'Pick between savings, checking, or joint account type.',
          'Complete KYC verification accurately for faster approval.',
          'Add a nominee so account records remain complete.',
        ],
      ),
      const FormGuide(
        id: 'guide-visa',
        title: 'Tourist Visa Form Essentials',
        subtitle: 'Navigate travel dates, itinerary fields, and sponsor declarations.',
        category: GuideCategory.travel,
        readMinutes: 5,
        difficulty: 'Intermediate',
        isFeatured: false,
        checklist: [
          'Passport valid for at least 6 months',
          'Confirmed round-trip travel itinerary',
          'Accommodation details and proof of funds',
        ],
        keySteps: [
          'Double-check passport number and expiry date twice.',
          'Align intended entry and exit dates with your itinerary.',
          'Answer background questions honestly and consistently.',
        ],
      ),
    ];
  }
}
