import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Contract for loading and tracking Formly guides.
abstract interface class GuidesRepository {
  List<FormGuide> fetchAll();
  void markViewed(String guideId, DateTime timestamp);
}

/// Seeded in-memory [GuidesRepository] with 12 categorized form guides
/// across Government, Education, Employment, Banking, Certificates,
/// and Personal Documents.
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
      // Government (2)
      FormGuide(
        id: 'guide-passport',
        title: 'Passport Application Guide',
        subtitle:
            'Avoid common delays on renewal, photo rules, and address proofs.',
        category: GuideCategory.government,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(minutes: 42)),
        checklist: const [
          'Proof of citizenship or birth certificate',
          'Recent compliant passport photo',
          'Valid proof of current residential address',
        ],
        keySteps: const [
          'Select new application or renewal based on expiry date.',
          'Fill name fields exactly as printed on official IDs.',
          'Save your appointment reference number after submitting.',
        ],
        keywords: const ['passport', 'renewal', 'travel', 'visa', 'id', 'citizenship'],
        popularityScore: 98,
        publishedDaysAgo: 4,
        isRecommended: true,
      ),
      const FormGuide(
        id: 'guide-voter-id',
        title: 'Voter ID Registration Form',
        subtitle:
            'Register as a new voter or update your residential constituency.',
        category: GuideCategory.government,
        readMinutes: 3,
        difficulty: 'Beginner',
        isFeatured: false,
        checklist: [
          'Age proof document (birth certificate or school ID)',
          'Current residential address proof',
          'Recent passport-size photograph',
        ],
        keySteps: [
          'Verify your constituency name using your postal code.',
          'Check spelling of parents or guardian names carefully.',
          'Keep the acknowledgment slip to track card dispatch.',
        ],
        keywords: ['voter', 'election', 'id', 'address', 'government'],
        popularityScore: 81,
        publishedDaysAgo: 1,
      ),

      // Education (2)
      FormGuide(
        id: 'guide-scholarship',
        title: 'Scholarship & Aid Application',
        subtitle:
            'Organize academic transcripts, family details, and essay prompts.',
        category: GuideCategory.education,
        readMinutes: 6,
        difficulty: 'Intermediate',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(hours: 3)),
        checklist: const [
          'Latest academic transcripts',
          'Proof of enrollment or admission letter',
          'Income verification documents (if need-based)',
        ],
        keySteps: const [
          'Review eligibility criteria and deadlines before starting.',
          'Draft short-answer essays separately and proofread.',
          'Upload legible PDF or image scans under file limits.',
        ],
        keywords: const ['scholarship', 'grant', 'financial aid', 'student', 'tuition', 'college'],
        popularityScore: 94,
        publishedDaysAgo: 5,
        isRecommended: true,
      ),
      const FormGuide(
        id: 'guide-admission',
        title: 'College Admission Form Guide',
        subtitle:
            'Step through program codes, mark sheets, and fee receipt sections.',
        category: GuideCategory.education,
        readMinutes: 5,
        difficulty: 'Easy',
        isFeatured: false,
        checklist: [
          'High school or degree mark sheets',
          'Transfer or migration certificate',
          'Valid email and active phone number for alerts',
        ],
        keySteps: [
          'List program preferences in exact priority order.',
          'Enter grades accurately as shown on your mark sheet.',
          'Download the confirmed application PDF before closing.',
        ],
        keywords: ['admission', 'university', 'college', 'enrollment', 'transcript', 'student'],
        popularityScore: 84,
        publishedDaysAgo: 2,
      ),

      // Employment (2)
      const FormGuide(
        id: 'guide-job-app',
        title: 'Job Application Walkthrough',
        subtitle:
            'Structure work history, references, and role-specific responses.',
        category: GuideCategory.employment,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: true,
        checklist: [
          'Updated resume in PDF format',
          'Employment dates and job titles',
          'Two professional reference contacts',
        ],
        keySteps: [
          'Align summary dates with your attached resume.',
          'Use concise bullet points for key achievements.',
          'Verify phone number and email before final review.',
        ],
        keywords: ['job', 'resume', 'cv', 'career', 'interview', 'hiring', 'references'],
        popularityScore: 96,
        publishedDaysAgo: 6,
        isRecommended: true,
      ),
      const FormGuide(
        id: 'guide-onboarding',
        title: 'Employee Onboarding Packet',
        subtitle:
            'Understand payroll details, emergency contacts, and HR declarations.',
        category: GuideCategory.employment,
        readMinutes: 5,
        difficulty: 'Beginner',
        isFeatured: false,
        checklist: [
          'Government photo ID and tax number',
          'Bank account details for direct deposit',
          'Emergency contact name and phone number',
        ],
        keySteps: [
          'Confirm legal name matches your bank account record.',
          'Review policy acknowledgments before signing digitally.',
          'Submit forms prior to your start date to avoid payroll lag.',
        ],
        keywords: ['onboarding', 'hr', 'payroll', 'direct deposit', 'employee', 'tax'],
        popularityScore: 79,
        publishedDaysAgo: 1,
      ),

      // Banking (2)
      FormGuide(
        id: 'guide-bank',
        title: 'Opening a Bank Account',
        subtitle:
            'Understand KYC fields, nominee sections, and account types.',
        category: GuideCategory.banking,
        readMinutes: 3,
        difficulty: 'Easy',
        isFeatured: true,
        lastViewedAt: now.subtract(const Duration(hours: 8)),
        checklist: const [
          'Primary identity document',
          'Proof of residential address',
          'Nominee full name and relationship',
        ],
        keySteps: const [
          'Choose savings, checking, or joint account type.',
          'Complete KYC verification accurately for fast approval.',
          'Add a nominee so account records stay complete.',
        ],
        keywords: const ['bank', 'kyc', 'savings', 'checking', 'nominee', 'account'],
        popularityScore: 92,
        publishedDaysAgo: 8,
        isRecommended: true,
      ),
      const FormGuide(
        id: 'guide-loan',
        title: 'Loan & Credit Application Form',
        subtitle:
            'Prepare income proof, monthly expenses, and collateral details.',
        category: GuideCategory.banking,
        readMinutes: 6,
        difficulty: 'Intermediate',
        isFeatured: false,
        checklist: [
          'Last 3 to 6 months bank statements',
          'Salary slips or annual tax return',
          'Existing loan or liability summary',
        ],
        keySteps: [
          'State net monthly income after mandatory deductions.',
          'Compare interest rates and tenure terms carefully.',
          'Review total repayment summary before accepting.',
        ],
        keywords: ['loan', 'credit', 'mortgage', 'emi', 'income', 'bank statement'],
        popularityScore: 82,
        publishedDaysAgo: 3,
      ),

      // Certificates (2)
      const FormGuide(
        id: 'guide-birth-cert',
        title: 'Birth Certificate Request',
        subtitle:
            'Navigate hospital record references, parent names, and delivery.',
        category: GuideCategory.certificates,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: false,
        checklist: [
          'Hospital birth record or discharge summary',
          'Identity proofs for both parents',
          'Registered permanent address proof',
        ],
        keySteps: [
          'Double-check date, time, and place of birth fields.',
          'Ensure parent names match their ID proofs verbatim.',
          'Choose digital copy, postal delivery, or office pickup.',
        ],
        keywords: ['birth', 'certificate', 'hospital', 'parents', 'official record'],
        popularityScore: 88,
        publishedDaysAgo: 2,
      ),
      const FormGuide(
        id: 'guide-income-cert',
        title: 'Income & Residence Certificate',
        subtitle:
            'Clear steps for official verification used in aid and subsidies.',
        category: GuideCategory.certificates,
        readMinutes: 4,
        difficulty: 'Intermediate',
        isFeatured: false,
        checklist: [
          'Annual income proof or employer letter',
          'Utility bill or rental agreement for address',
          'Identity proof and signed self-declaration',
        ],
        keySteps: [
          'Sum all household income sources accurately.',
          'Verify certificate validity period for your target form.',
          'Save your application ID to download once issued.',
        ],
        keywords: ['income', 'residence', 'domicile', 'certificate', 'address proof', 'subsidy'],
        popularityScore: 86,
        publishedDaysAgo: 3,
        isRecommended: true,
      ),

      // Personal Documents (2)
      FormGuide(
        id: 'guide-health',
        title: 'Health Insurance Claim Checklist',
        subtitle:
            'How to fill policy numbers, itemized bills, and reimbursement forms.',
        category: GuideCategory.personalDocuments,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: false,
        lastViewedAt: now.subtract(const Duration(days: 1)),
        checklist: const [
          'Insurance policy card and member ID',
          'Itemized hospital or clinic invoice',
          'Doctor prescription or discharge summary',
        ],
        keySteps: const [
          'Confirm policyholder and patient details are both filled.',
          'List dates of service alongside itemized invoice totals.',
          'Retain a copy of the submitted claim for follow-ups.',
        ],
        keywords: const ['health', 'insurance', 'claim', 'medical', 'hospital', 'reimbursement'],
        popularityScore: 90,
        publishedDaysAgo: 10,
        isRecommended: true,
      ),
      const FormGuide(
        id: 'guide-lease',
        title: 'Rental Lease Application Form',
        subtitle:
            'Review deposit terms, tenant history, and move-in checklists.',
        category: GuideCategory.personalDocuments,
        readMinutes: 5,
        difficulty: 'Beginner',
        isFeatured: false,
        checklist: [
          'Photo ID and current address details',
          'Proof of income or employment letter',
          'Previous landlord contact reference',
        ],
        keySteps: [
          'Verify monthly rent, utilities, and security deposit.',
          'Note lease duration and renewal notice window.',
          'Keep a signed copy of both lease and move-in photos.',
        ],
        keywords: ['lease', 'rent', 'rental', 'tenant', 'deposit', 'apartment', 'housing'],
        popularityScore: 76,
        publishedDaysAgo: 0,
      ),
    ];
  }
}
