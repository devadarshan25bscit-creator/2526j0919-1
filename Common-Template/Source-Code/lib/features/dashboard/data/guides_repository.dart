import 'package:formly/features/dashboard/domain/guide_models.dart';

/// Contract for loading and tracking Formly guides.
abstract interface class GuidesRepository {
  List<FormGuide> fetchAll();
  void markViewed(String guideId, DateTime timestamp);
}

/// Seeded in-memory [GuidesRepository] with 12 detailed form guides covering
/// Government, Education, Employment, Banking, Certificates, and Personal Documents.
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
      // ── Government (2) ──────────────────────────────────────────────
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
        purpose:
            'Used to apply for a new national passport or renew an expiring one '
            'for international travel and verified proof of citizenship.',
        eligibility: const [
          'Citizen of the issuing country by birth or naturalization.',
          'Minors require consent and ID proof from parents or legal guardians.',
          'No active legal restriction preventing international travel.',
        ],
        checklist: const [
          'Proof of citizenship or birth certificate',
          'Recent compliant passport photo',
          'Valid proof of current residential address',
          'Previous passport (if applying for renewal)',
        ],
        feeSummary:
            'Standard application fees vary by age, page count, and expedited '
            'processing. Verify exact rates on your official passport portal.',
        deadlineInfo:
            'Open year-round. Apply at least 8–12 weeks before planned travel '
            'or 6 months before current passport expiry.',
        officialLinks: const [
          OfficialLink(
            label: 'U.S. Passport Services',
            url: 'https://travel.state.gov',
            note: 'Forms, photos & processing times',
          ),
          OfficialLink(
            label: 'Government Services Directory',
            url: 'https://www.usa.gov',
            note: 'Official portal reference (check your region)',
          ),
        ],
        sampleFields: const [
          SampleFieldExplanation(
            fieldLabel: 'Surname / Given Names',
            simpleExplanation:
                'Surname is your family or last name. Given names are your first '
                'and middle names exactly as shown on your birth record.',
            sampleValue: 'Surname: SAMPLE  |  Given: JANE ALEX',
            commonMistake:
                'Do not use initials, nicknames, or reorder first and last names.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Place of Birth',
            simpleExplanation:
                'Write the city or town and country where you were born—not '
                'necessarily where you currently live.',
            sampleValue: 'Example City, Example State',
            commonMistake:
                'Entering your current home city instead of your birth city.',
          ),
        ],
        keySteps: const [
          'Select new application or renewal based on expiry date.',
          'Fill name fields exactly as printed on official IDs.',
          'Upload or attach compliant passport photographs.',
          'Pay the applicable fee and book an appointment slot.',
          'Save your appointment reference number to track delivery.',
        ],
        keywords: const [
          'passport',
          'renewal',
          'travel',
          'visa',
          'id',
          'citizenship',
        ],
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
        purpose:
            'Enrolls eligible residents onto the electoral roll or updates an '
            'existing address so you can vote in local and national elections.',
        eligibility: [
          'Meets the legal minimum voting age on the qualifying date.',
          'Citizen residing in the target voting constituency.',
          'Not already actively registered under another address.',
        ],
        checklist: [
          'Age proof document (birth certificate or school ID)',
          'Current residential address proof',
          'Recent passport-size photograph',
        ],
        feeSummary:
            'Free. Voter registration does not charge an application fee.',
        deadlineInfo:
            'Open year-round; updates close shortly before scheduled election '
            'dates depending on regional rules.',
        officialLinks: [
          OfficialLink(
            label: 'National Voter Portal',
            url: 'https://vote.gov',
            note: 'Registration guidance & deadlines',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Electoral District / Constituency',
            simpleExplanation:
                'The local voting area tied to your current home address. '
                'Look it up automatically with your postal code.',
            sampleValue: 'District 04 – North Example Ward',
            commonMistake:
                'Selecting your previous neighborhood after moving homes.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Residential Address',
            simpleExplanation:
                'Your permanent physical living address where you actually sleep, '
                'not a P.O. box.',
            sampleValue: '123 Example Street, Apt 4B, 10001',
            commonMistake: 'Entering a mailing-only P.O. box as your residence.',
          ),
        ],
        keySteps: [
          'Verify your constituency name using your postal code.',
          'Check spelling of parents or guardian names carefully.',
          'Attach clear proof of age and current address.',
          'Keep the acknowledgment slip to track card dispatch.',
        ],
        keywords: ['voter', 'election', 'id', 'address', 'government'],
        popularityScore: 81,
        publishedDaysAgo: 1,
      ),

      // ── Education (2) ───────────────────────────────────────────────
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
        purpose:
            'Requests merit-based or need-based tuition assistance from schools, '
            'universities, foundations, or government education programs.',
        eligibility: const [
          'Enrolled or accepted into an accredited school or degree program.',
          'Meets minimum GPA, course, or household income guidelines.',
          'Submits all supporting documents prior to the stated cutoff.',
        ],
        checklist: const [
          'Latest academic transcripts',
          'Proof of enrollment or admission letter',
          'Income verification documents (if need-based)',
          'Personal statement or recommendation letters',
        ],
        feeSummary:
            'Usually free. Never pay third-party sites that guarantee awards; '
            'verify directly through official education portals.',
        deadlineInfo:
            'Seasonal cycles—typically open 3–6 months before the academic term. '
            'Submit at least 1 week early to avoid portal traffic.',
        officialLinks: const [
          OfficialLink(
            label: 'Federal Student Aid',
            url: 'https://studentaid.gov',
            note: 'Official grants & aid forms',
          ),
        ],
        sampleFields: const [
          SampleFieldExplanation(
            fieldLabel: 'Annual Household Income',
            simpleExplanation:
                'Total yearly income earned by the household before taxes, '
                'matching official tax slips or employer letters.',
            sampleValue: '\$42,000 (illustrative yearly total)',
            commonMistake:
                'Entering a single month of pay instead of the full 12-month total.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Enrollment Status',
            simpleExplanation:
                'Shows whether you attend classes full-time or part-time '
                'for the upcoming academic term.',
            sampleValue: 'Full-Time (12+ credits/term)',
            commonMistake:
                'Marking graduated when you are still enrolled in courses.',
          ),
        ],
        keySteps: const [
          'Review eligibility criteria and deadlines before starting.',
          'Gather transcripts and income proof in PDF format.',
          'Draft short-answer essays separately and proofread.',
          'Request recommendation letters well ahead of time.',
          'Verify all attachments are legible and save confirmation.',
        ],
        keywords: const [
          'scholarship',
          'grant',
          'financial aid',
          'student',
          'tuition',
          'college',
        ],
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
        purpose:
            'Submits your academic history, course preferences, and identity '
            'details to apply for undergraduate or postgraduate admission.',
        eligibility: [
          'Completed prerequisite secondary or undergraduate qualification.',
          'Meets program-specific entrance exam or subject requirements.',
          'Valid contact details for official offer letters.',
        ],
        checklist: [
          'High school or degree mark sheets',
          'Transfer or migration certificate',
          'Entrance exam scorecard (if applicable)',
          'Valid email and active phone number for alerts',
        ],
        feeSummary:
            'Application fees vary by institution and applicant category; '
            'many schools offer need-based fee waivers.',
        deadlineInfo:
            'Follow institution early-action and regular admission calendars. '
            'Missing the cutoff typically defers entry to the next term.',
        officialLinks: [
          OfficialLink(
            label: 'U.S. Department of Education',
            url: 'https://www.ed.gov',
            note: 'Accreditation & higher education resources',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Cumulative GPA / Grade Scale',
            simpleExplanation:
                'Your overall average across completed semesters, written along '
                'with the scale your school uses.',
            sampleValue: '3.6 / 4.0 (or 84% equivalent)',
            commonMistake:
                'Converting grades manually when the form asks for your original scale.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Program Preference Code',
            simpleExplanation:
                'A short identifier representing your first-choice degree or major.',
            sampleValue: 'CS-UG-01 (Computer Science)',
            commonMistake: 'Entering a campus code instead of the degree code.',
          ),
        ],
        keySteps: [
          'List program preferences in exact priority order.',
          'Enter grades accurately as shown on your mark sheet.',
          'Upload scanned documents within specified file sizes.',
          'Pay the application fee and download the PDF receipt.',
        ],
        keywords: [
          'admission',
          'university',
          'college',
          'enrollment',
          'transcript',
          'student',
        ],
        popularityScore: 84,
        publishedDaysAgo: 2,
      ),

      // ── Employment (2) ──────────────────────────────────────────────
      const FormGuide(
        id: 'guide-job-app',
        title: 'Job Application Walkthrough',
        subtitle:
            'Structure work history, references, and role-specific responses.',
        category: GuideCategory.employment,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: true,
        purpose:
            'Standardizes candidate background, qualifications, work history, '
            'and contact details so hiring teams can fairly evaluate your fit.',
        eligibility: [
          'Meets essential role skills or educational equivalency.',
          'Authorized to work in the job location (or requests sponsorship).',
          'Provides accurate, verifiable employment dates and contacts.',
        ],
        checklist: [
          'Updated resume in PDF format',
          'Employment dates, job titles, and employer names',
          'Two professional reference contacts',
          'Portfolio link or cover letter (optional)',
        ],
        feeSummary:
            'Free. Legitimate employers never charge candidates to apply.',
        deadlineInfo:
            'Many listings accept rolling applications until filled. '
            'Applying within the first 7 days often improves visibility.',
        officialLinks: [
          OfficialLink(
            label: 'U.S. Department of Labor',
            url: 'https://www.dol.gov',
            note: 'Worker rights & employment guidance',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Notice Period / Earliest Start',
            simpleExplanation:
                'How much time you need to finish your current role before '
                'joining the new employer.',
            sampleValue: '2 weeks (or Immediate)',
            commonMistake:
                'Leaving this blank when recruiters filter by availability.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Expected Compensation',
            simpleExplanation:
                'Your realistic target pay expressed clearly as a yearly or '
                'hourly range before tax.',
            sampleValue: '\$55,000 – \$62,000 / year (example)',
            commonMistake:
                'Forgetting to specify whether the number is monthly or annual.',
          ),
        ],
        keySteps: [
          'Read the job description and tailor your summary.',
          'Align employment dates exactly with your attached resume.',
          'Use concise, outcome-focused bullet points for achievements.',
          'Double-check phone number, email, and links before submitting.',
        ],
        keywords: [
          'job',
          'resume',
          'cv',
          'career',
          'interview',
          'hiring',
          'references',
        ],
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
        purpose:
            'Sets up payroll, tax withholding, emergency contacts, and workplace '
            'policy acknowledgments when starting a new role.',
        eligibility: [
          'Accepted a formal written job offer.',
          'Ready to verify legal work authorization and identity.',
        ],
        checklist: [
          'Government photo ID and tax number',
          'Bank account details for direct deposit',
          'Emergency contact name and phone number',
        ],
        feeSummary: 'Free. Provided directly by your employer HR portal.',
        deadlineInfo:
            'Typically due before your first day or within your first 3 '
            'business days to prevent payroll delays.',
        officialLinks: [
          OfficialLink(
            label: 'U.S. Department of Labor',
            url: 'https://www.dol.gov',
            note: 'Employment compliance & workplace standards',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Bank Routing Number',
            simpleExplanation:
                'A bank identifier code that directs your paycheck to the right '
                'branch or institution (different from your personal account number).',
            sampleValue: '000000000 (9-digit sample format)',
            commonMistake:
                'Swapping the routing number with your personal account number.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Emergency Contact Relationship',
            simpleExplanation:
                'Who HR should call in an urgent situation and how they know you.',
            sampleValue: 'Sam Sample (Sibling) – 555-0100',
            commonMistake:
                'Listing yourself instead of another reachable person.',
          ),
        ],
        keySteps: [
          'Confirm legal name matches your bank account record.',
          'Enter routing and account numbers carefully for direct deposit.',
          'Review policy acknowledgments and handbook before signing.',
          'Submit forms early and retain copies of signed PDFs.',
        ],
        keywords: [
          'onboarding',
          'hr',
          'payroll',
          'direct deposit',
          'employee',
          'tax',
        ],
        popularityScore: 79,
        publishedDaysAgo: 1,
      ),

      // ── Banking (2) ─────────────────────────────────────────────────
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
        purpose:
            'Creates a personal savings, checking, or joint deposit account while '
            'completing mandatory Know Your Customer (KYC) identity verification.',
        eligibility: const [
          'Meets minimum age for the chosen account type (guardian needed for minors).',
          'Holds valid government identity and residential address proofs.',
        ],
        checklist: const [
          'Primary identity document',
          'Proof of residential address',
          'Tax identification number (where required)',
          'Nominee full name and relationship',
        ],
        feeSummary:
            'Account opening is usually free; minimum balance rules or monthly '
            'maintenance fees vary by bank and account tier.',
        deadlineInfo:
            'Open year-round. Digital KYC accounts often activate within '
            '24–48 hours after document verification.',
        officialLinks: const [
          OfficialLink(
            label: 'Consumer Financial Protection Bureau',
            url: 'https://www.consumerfinance.gov',
            note: 'Independent banking & account fee guides',
          ),
        ],
        sampleFields: const [
          SampleFieldExplanation(
            fieldLabel: 'Nominee / Beneficiary',
            simpleExplanation:
                'A trusted family member or person designated to handle account '
                'funds if anything happens to the account holder.',
            sampleValue: 'Taylor Sample (Parent)',
            commonMistake:
                'Skipping this optional field and leaving records incomplete.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'KYC Verification Address',
            simpleExplanation:
                'The address that matches your submitted utility bill, lease, '
                'or official ID for "Know Your Customer" verification.',
            sampleValue: '100 Main Sample Rd, Suite 2',
            commonMistake:
                'Uploading an ID whose address differs from what you typed.',
          ),
        ],
        keySteps: const [
          'Choose savings, checking, or joint account type.',
          'Review fee schedules and minimum balance rules.',
          'Complete KYC verification accurately for fast approval.',
          'Add a nominee so account records remain complete.',
        ],
        keywords: const [
          'bank',
          'kyc',
          'savings',
          'checking',
          'nominee',
          'account',
        ],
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
        purpose:
            'Evaluates your income, credit profile, and repayment capacity when '
            'applying for a personal, auto, education, or home loan.',
        eligibility: [
          'Adult applicant with verifiable regular income source.',
          'Meets lender credit-score and debt-to-income criteria.',
          'Co-signer or collateral may be required for larger loans.',
        ],
        checklist: [
          'Last 3 to 6 months bank statements',
          'Salary slips or annual tax return',
          'Existing loan or liability summary',
          'Identity and residential address proofs',
        ],
        feeSummary:
            'Lenders may charge processing or origination fees; always compare '
            'APR, prepayment terms, and total repayment cost.',
        deadlineInfo:
            'Available year-round. Pre-approval offers typically remain valid '
            'for 30–60 days.',
        officialLinks: [
          OfficialLink(
            label: 'Consumer Financial Protection Bureau',
            url: 'https://www.consumerfinance.gov',
            note: 'Loan comparison & borrower rights',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Net Monthly Income',
            simpleExplanation:
                'Your actual take-home pay deposited into your bank each month '
                'after taxes and mandatory deductions.',
            sampleValue: '\$3,400 / month (after tax)',
            commonMistake:
                'Entering pre-tax gross pay when the form asks for take-home pay.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Existing Monthly Obligations',
            simpleExplanation:
                'Sum of current recurring debt payments such as car loans, '
                'student loans, or minimum credit card dues.',
            sampleValue: '\$450 / month (example)',
            commonMistake:
                'Forgetting existing EMIs or installment plans.',
          ),
        ],
        keySteps: [
          'Calculate net monthly income after mandatory deductions.',
          'Compare interest rates, APR, and tenure terms across lenders.',
          'Upload recent, unedited bank statements and income slips.',
          'Review the full repayment disclosure before signing.',
        ],
        keywords: [
          'loan',
          'credit',
          'mortgage',
          'emi',
          'income',
          'bank statement',
        ],
        popularityScore: 82,
        publishedDaysAgo: 3,
      ),

      // ── Certificates (2) ────────────────────────────────────────────
      const FormGuide(
        id: 'guide-birth-cert',
        title: 'Birth Certificate Request',
        subtitle:
            'Navigate hospital record references, parent names, and delivery.',
        category: GuideCategory.certificates,
        readMinutes: 4,
        difficulty: 'Easy',
        isFeatured: false,
        purpose:
            'Requests an official certified copy of a birth record needed for '
            'passports, school enrollment, banking, and government IDs.',
        eligibility: [
          'Person named on the record, parent, or legal guardian.',
          'Authorized representative with signed consent where required.',
        ],
        checklist: [
          'Hospital birth record or discharge summary',
          'Identity proofs for both parents or applicant',
          'Registered permanent address proof',
        ],
        feeSummary:
            'Small nominal fee per certified copy depending on municipal or '
            'vital records office, plus optional expedited shipping.',
        deadlineInfo:
            'New births should be registered promptly (often within 21–30 days). '
            'Certified copy requests are accepted year-round.',
        officialLinks: [
          OfficialLink(
            label: 'CDC Vital Records Directory',
            url: 'https://www.cdc.gov/nchs/w2w/',
            note: 'Where to write for birth & vital records',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Parent Full Birth Name',
            simpleExplanation:
                'The parent’s full legal name prior to any marriage or name '
                'change, matching the original hospital record.',
            sampleValue: 'Robin Lee Example',
            commonMistake:
                'Using a shortened name or married surname when birth name is requested.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Date Format (MM/DD vs DD/MM)',
            simpleExplanation:
                'Check the tiny hint beneath the box before entering day and month.',
            sampleValue: '2026-04-15 (April 15, 2026)',
            commonMistake:
                'Reversing day and month when numbers are 12 or under.',
          ),
        ],
        keySteps: [
          'Double-check date, time, and place of birth fields.',
          'Ensure parent names match their ID proofs verbatim.',
          'Select number of certified copies you need.',
          'Choose digital copy, postal delivery, or office pickup.',
        ],
        keywords: [
          'birth',
          'certificate',
          'hospital',
          'parents',
          'official record',
        ],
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
        purpose:
            'Officially certifies annual household income or local residence for '
            'scholarships, public subsidies, fee waivers, and quota programs.',
        eligibility: [
          'Permanent or qualifying resident of the issuing district.',
          'Can substantiate income through slips, tax returns, or affidavit.',
        ],
        checklist: [
          'Annual income proof or employer letter',
          'Utility bill or rental agreement for address',
          'Identity proof and signed self-declaration',
        ],
        feeSummary:
            'Typically nominal or waived for eligible students and low-income '
            'applicants; verify on your local civic portal.',
        deadlineInfo:
            'Processing takes 1–3 weeks. Many income certificates remain valid '
            'for one financial year—renew before scholarship seasons.',
        officialLinks: [
          OfficialLink(
            label: 'Government Services Directory',
            url: 'https://www.usa.gov',
            note: 'Find your local civic/district issuing portal',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Financial Year',
            simpleExplanation:
                'The 12-month tax or accounting period the certificate covers '
                '(often April–March or January–December depending on region).',
            sampleValue: 'FY 2025–2026 (illustrative)',
            commonMistake:
                'Selecting the current ongoing year when the previous completed year is needed.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Duration of Residence',
            simpleExplanation:
                'Total uninterrupted years you have lived in the district or state.',
            sampleValue: '5 years, 6 months',
            commonMistake:
                'Writing only the time at your newest apartment if you lived in the same city.',
          ),
        ],
        keySteps: [
          'Sum all household income sources accurately.',
          'Verify certificate validity period for your target application.',
          'Submit self-declaration alongside supporting proofs.',
          'Save your application ID to download the signed certificate.',
        ],
        keywords: [
          'income',
          'residence',
          'domicile',
          'certificate',
          'address proof',
          'subsidy',
        ],
        popularityScore: 86,
        publishedDaysAgo: 3,
        isRecommended: true,
      ),

      // ── Personal Documents (2) ──────────────────────────────────────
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
        purpose:
            'Submits medical treatment invoices and doctor notes to your insurer '
            'for direct settlement or post-treatment reimbursement.',
        eligibility: const [
          'Active insurance policy covering the treatment date.',
          'Service is eligible under your plan benefits and exclusions.',
        ],
        checklist: const [
          'Insurance policy card and member ID',
          'Itemized hospital or clinic invoice',
          'Doctor prescription or discharge summary',
          'Payment receipts for reimbursement claims',
        ],
        feeSummary:
            'No filing fee to submit a claim. Out-of-pocket costs depend on your '
            'plan deductible, copay, or coinsurance terms.',
        deadlineInfo:
            'Most insurers require submission within 15–90 days from discharge '
            'or treatment date. Check your policy booklet for exact windows.',
        officialLinks: const [
          OfficialLink(
            label: 'HealthCare.gov',
            url: 'https://www.healthcare.gov',
            note: 'Coverage basics & appeal rights',
          ),
        ],
        sampleFields: const [
          SampleFieldExplanation(
            fieldLabel: 'Member ID vs. Group Number',
            simpleExplanation:
                'Member ID uniquely identifies you on the plan; Group Number '
                'identifies your employer or organization policy.',
            sampleValue: 'Member: ABC1234567  |  Group: GRP-001',
            commonMistake:
                'Typing the Group Number into the Member ID box.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Itemized Invoice Total',
            simpleExplanation:
                'A breakdown listing each medical service and cost individually, '
                'not just a credit-card slip showing one lump sum.',
            sampleValue: 'Invoice #SAMPLE-88: \$240.00 itemized',
            commonMistake:
                'Attaching a payment receipt without the detailed clinic bill.',
          ),
        ],
        keySteps: const [
          'Confirm policyholder and patient details are both filled.',
          'List dates of service alongside itemized invoice totals.',
          'Attach readable prescriptions, lab reports, and receipts.',
          'Retain digital copies of the claim and reference ID.',
        ],
        keywords: const [
          'health',
          'insurance',
          'claim',
          'medical',
          'hospital',
          'reimbursement',
        ],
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
        purpose:
            'Provides landlords or property managers with tenant identity, '
            'rental history, and income details to approve a housing lease.',
        eligibility: [
          'Meets legal age to enter a residential lease contract.',
          'Demonstrates stable income or provides an approved guarantor.',
        ],
        checklist: [
          'Photo ID and current address details',
          'Proof of income or employment letter',
          'Previous landlord contact reference',
        ],
        feeSummary:
            'Some landlords charge a small credit/background screening fee. '
            'Always request a written receipt before paying deposits.',
        deadlineInfo:
            'Units are typically leased first-come, first-served after '
            'verification. Carefully review renewal notice periods in the lease.',
        officialLinks: [
          OfficialLink(
            label: 'HUD Renting Guidance',
            url: 'https://www.hud.gov',
            note: 'Tenant rights & fair housing information',
          ),
        ],
        sampleFields: [
          SampleFieldExplanation(
            fieldLabel: 'Security Deposit vs. Monthly Rent',
            simpleExplanation:
                'The security deposit is a refundable upfront sum held for damage '
                'protection, separate from your recurring monthly rent.',
            sampleValue: 'Rent: \$1,200/mo  |  Deposit: \$1,200 refundable',
            commonMistake:
                'Assuming the security deposit automatically pays your last month’s rent.',
          ),
          SampleFieldExplanation(
            fieldLabel: 'Notice-to-Vacate Window',
            simpleExplanation:
                'How many days in advance you must tell the landlord in writing '
                'before moving out to avoid automatic renewal fees.',
            sampleValue: '30 days written notice before lease end',
            commonMistake:
                'Giving verbal notice instead of the written notice specified in the lease.',
          ),
        ],
        keySteps: [
          'Verify monthly rent, included utilities, and security deposit.',
          'Check lease duration, pet rules, and renewal notice window.',
          'Document apartment condition with dated move-in photos.',
          'Keep a signed copy of the lease and payment receipts.',
        ],
        keywords: [
          'lease',
          'rent',
          'rental',
          'tenant',
          'deposit',
          'apartment',
          'housing',
        ],
        popularityScore: 76,
        publishedDaysAgo: 0,
      ),
    ];
  }
}
