import '../models/scheme.dart';

const List<GovernmentScheme> seedSchemes = [
  GovernmentScheme(
    id: 'post-matric-scholarship',
    title: 'Post-Matric Scholarship for Higher Studies',
    shortCode: 'PMS-EDU',
    category: SchemeCategory.education,
    ministry: 'Ministry of Social Justice & Education Portal',
    benefitHighlight: 'Tuition + ₹3,000–₹13,500/yr maintenance',
    benefits: [
      'Full reimbursement of mandatory non-refundable college tuition and exam fees.',
      'Annual maintenance allowance: ₹3,000–₹7,000 for day scholars and up to ₹13,500 for hostellers.',
      'Direct Benefit Transfer (DBT) straight into the student Aadhaar-seeded bank account.',
    ],
    overview:
        'Helps students from low-income households continue college, diploma, or technical courses with tuition reimbursement and maintenance support.',
    applicationMode: 'National Scholarship Portal (NSP)',
    deadlineInfo: 'Annual cycle: Aug – Nov',
    helpline: '0120-6619540',
    verifiedDate: '29 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'National Scholarship Portal (Apply Online)',
        url: 'https://scholarships.gov.in',
      ),
      SchemeLink(
        label: 'OTR One-Time Registration Guide',
        url: 'https://scholarships.gov.in/otrapplication',
      ),
    ],
    eligibility: [
      'Enrolled in Class 11, 12, ITI, diploma, UG, or PG study at a recognized institution.',
      'Annual family income ₹2,50,000 or below.',
      'Aadhaar-seeded active savings bank account in student name.',
    ],
    documents: [
      SchemeDocument(
        id: 'pms-doc-aadhaar',
        label: 'Aadhaar Card & OTR ID',
        requiredDoc: true,
        hint: 'Generate One-Time Registration (OTR) ID on the portal.',
        example: 'Example: 14-digit OTR linked to student mobile + Aadhaar.',
      ),
      SchemeDocument(
        id: 'pms-doc-income',
        label: 'Valid Family Income Certificate',
        requiredDoc: true,
        hint: 'Issued by Tahsildar / Tehsildar for the current financial year.',
        example: 'Example: Digital Revenue Certificate #INC/2026/4419 (₹1,85,000/yr).',
      ),
      SchemeDocument(
        id: 'pms-doc-bonafide',
        label: 'College Bonafide & Fee Receipt',
        requiredDoc: true,
        hint: 'Stamped institution letter showing non-refundable tuition fees.',
        example: 'Example: 2026–27 B.Sc. receipt showing ₹14,200 tuition.',
      ),
      SchemeDocument(
        id: 'pms-doc-bank',
        label: 'NPCI-Seeded Bank Passbook',
        requiredDoc: true,
        hint: 'Confirm DBT mapping at your bank branch.',
        example: 'Example: Student account passbook front page + DBT active SMS.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'First-Year Polytechnic Student',
        profile: 'Aarav, 18, Government Polytechnic; family income ₹1,90,000/yr.',
        outcome: 'Receives ₹8,500 tuition reimbursement plus ₹5,500 annual allowance.',
        takeaway: 'Upload non-refundable tuition receipts separately from refundable caution deposits.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'pms-step-1',
        title: 'Complete OTR & Bank DBT Check',
        channel: 'NSP Portal + Bank Branch',
        timeline: 'Day 1–2',
        detail: 'Generate OTR ID and confirm Aadhaar-bank DBT seeding.',
        portalUrl: 'https://scholarships.gov.in/otrapplication',
      ),
      SchemeStep(
        id: 'pms-step-2',
        title: 'Collect Revenue Income & Bonafide Letters',
        channel: 'e-District / College Office',
        timeline: 'Day 3–7',
        detail: 'Obtain current-year income certificate and college fee sheet.',
      ),
      SchemeStep(
        id: 'pms-step-3',
        title: 'Submit Form & Verify with Nodal Officer',
        channel: 'scholarships.gov.in',
        timeline: 'Day 8–14',
        detail: 'Lock online application and notify your college nodal officer.',
        portalUrl: 'https://scholarships.gov.in',
      ),
    ],
    tags: ['student', 'scholarship', 'college', 'tuition', 'nsp', 'otr'],
    isPopular: true,
  ),
  GovernmentScheme(
    id: 'ayushman-health-cover',
    title: 'Ayushman Bharat — PM-JAY Health Assurance',
    shortCode: 'PM-JAY',
    category: SchemeCategory.healthcare,
    ministry: 'National Health Authority (NHA)',
    benefitHighlight: '₹5,00,000/yr cashless family hospitalization',
    benefits: [
      'Up to ₹5,00,000 per family per year for secondary and tertiary hospitalization.',
      'Covers 1,900+ procedures, diagnostics, 3 days pre-hospitalization, and 15 days post-hospitalization medicines.',
      'Dedicated ₹5L Vaya Vandana senior citizen health cover for ages 70+ regardless of income.',
    ],
    overview:
        'Covers cashless secondary and tertiary surgeries, diagnostics, and hospitalization across empaneled hospitals, including dedicated 70+ senior coverage.',
    applicationMode: 'Beneficiary Portal / CSC / Ayushman Mitra Desk',
    deadlineInfo: 'Open year-round',
    helpline: '14555 (Toll-Free)',
    verifiedDate: '29 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'NHA Beneficiary e-KYC Portal',
        url: 'https://beneficiary.nha.gov.in',
      ),
      SchemeLink(
        label: 'Empaneled Hospital Search',
        url: 'https://hospitals.pmjay.gov.in',
      ),
    ],
    eligibility: [
      'Listed in SECC or eligible state Ration Card / PHH household records.',
      'All senior citizens aged 70+ qualify for Vaya Vandana senior cover.',
    ],
    documents: [
      SchemeDocument(
        id: 'pmjay-doc-aadhaar',
        label: 'Aadhaar Card of Family Members',
        requiredDoc: true,
        hint: 'Required for e-KYC card generation.',
        example: 'Example: Aadhaar linked to mobile for OTP or biometric verification.',
      ),
      SchemeDocument(
        id: 'pmjay-doc-ration',
        label: 'Ration Card / Family ID',
        requiredDoc: true,
        hint: 'Connects household members under one ₹5L cover.',
        example: 'Example: State PHH Ration Card listing 4 family members.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'Senior Citizen 70+ Independent Cover',
        profile: 'Lakshmi, 73, needs cataract and cardiac evaluation.',
        outcome: 'Enrolls via Aadhaar age verification and receives ₹5L cashless senior card.',
        takeaway: 'Verify hospital empanelment on the NHA locator before admission.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'pmjay-step-1',
        title: 'Check Household Eligibility Online',
        channel: 'beneficiary.nha.gov.in',
        timeline: '10 minutes',
        detail: 'Search via Ration Card or Aadhaar number.',
      ),
      SchemeStep(
        id: 'pmjay-step-2',
        title: 'Complete e-KYC & Download Card',
        channel: 'Self-Portal / CSC',
        timeline: 'Same day',
        detail: 'Download PDF Ayushman card and note nearby empaneled hospitals.',
      ),
    ],
    tags: ['health', 'hospital', 'insurance', 'ayushman', 'senior', 'cashless'],
    isPopular: true,
  ),
  GovernmentScheme(
    id: 'pm-kisan-income-support',
    title: 'PM-KISAN Farmer Income Support',
    shortCode: 'PM-KISAN',
    category: SchemeCategory.agriculture,
    ministry: 'Ministry of Agriculture & Farmers Welfare',
    benefitHighlight: '₹6,000/yr in 3 installments',
    benefits: [
      '₹6,000 annual financial support paid in three equal ₹2,000 installments every 4 months.',
      'Direct Aadhaar-linked bank transfer with zero intermediary deductions.',
    ],
    overview:
        'Transfers ₹2,000 every four months directly to Aadhaar-seeded bank accounts of eligible landholding farmer families.',
    applicationMode: 'PM-KISAN Portal / CSC / Revenue Office',
    deadlineInfo: 'Open year-round (e-KYC required)',
    helpline: '155261',
    verifiedDate: '28 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'PM-KISAN Official Portal',
        url: 'https://pmkisan.gov.in',
      ),
    ],
    eligibility: [
      'Applicant family holds cultivable agricultural land in state land records.',
      'Mandatory e-KYC and land seeding verification completed.',
    ],
    documents: [
      SchemeDocument(
        id: 'kisan-doc-aadhaar',
        label: 'Aadhaar Card (e-KYC Verified)',
        requiredDoc: true,
        hint: 'Complete OTP e-KYC on pmkisan.gov.in or at CSC.',
        example: 'Example: Green e-KYC status on farmer dashboard.',
      ),
      SchemeDocument(
        id: 'kisan-doc-land',
        label: 'Cultivable Land Record (Khata / Patta)',
        requiredDoc: true,
        hint: 'Digitized Record of Rights showing survey number.',
        example: 'Example: Patta / Khatauni extract #214 showing 1.2 acres.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'Updated Land Mutation Registration',
        profile: 'Suresh, 42, received 0.8 hectares via family land mutation.',
        outcome: 'Uploads digitized Patta extract and receives next ₹2,000 DBT installment.',
        takeaway: 'Ensure mutation is updated in state land records before registering.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'kisan-step-1',
        title: 'Verify Land Seeding & e-KYC Flags',
        channel: 'pmkisan.gov.in',
        timeline: '15 minutes',
        detail: 'Check Know Your Status for green Land Seeding and Bank Seeding.',
      ),
      SchemeStep(
        id: 'kisan-step-2',
        title: 'Submit Registration & Follow Up',
        channel: 'CSC / Block Agriculture Office',
        timeline: '10–20 days',
        detail: 'Track registration ID with local agricultural nodal officer.',
      ),
    ],
    tags: ['farmer', 'agriculture', 'kisan', 'land', 'dbt'],
    isPopular: true,
  ),
  GovernmentScheme(
    id: 'pmay-urban-housing',
    title: 'PMAY-Urban 2.0 Affordable Housing',
    shortCode: 'PMAY-U',
    category: SchemeCategory.housing,
    ministry: 'Ministry of Housing & Urban Affairs',
    benefitHighlight: 'Up to ₹2.5L assistance or 4% interest subsidy',
    benefits: [
      'Up to ₹2.50 lakh central + state construction assistance for EWS families building on owned land.',
      '4% home-loan interest subsidy (up to ₹1.80 lakh total benefit) for EWS/LIG/MIG homebuyers.',
    ],
    overview:
        'Supports urban families building or buying their first pucca home through Beneficiary-Led Construction or home-loan Interest Subsidy.',
    applicationMode: 'PMAY-U 2.0 Portal / Municipal Helpdesk',
    deadlineInfo: 'Municipal verification cycles',
    helpline: '1800-11-6163',
    verifiedDate: '27 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'PMAY-Urban 2.0 Unified Portal',
        url: 'https://pmaymis.gov.in',
      ),
    ],
    eligibility: [
      'Family does not own a pucca house anywhere in India.',
      'Annual income within EWS (≤₹3L), LIG (≤₹6L), or MIG (≤₹9L).',
    ],
    documents: [
      SchemeDocument(
        id: 'pmay-doc-income',
        label: 'Household Income Certificate',
        requiredDoc: true,
        hint: 'Revenue income certificate or ITR matching EWS/LIG/MIG.',
        example: 'Example: Tehsildar certificate confirming ₹4,40,000/yr (LIG).',
      ),
      SchemeDocument(
        id: 'pmay-doc-land',
        label: 'Plot Deed or Loan Sanction Letter',
        requiredDoc: true,
        hint: 'Plot title for self-construction or bank sanction letter for subsidy.',
        example: 'Example: Registered 600 sq.ft plot deed in applicant name.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'First-Time Urban Homebuyer',
        profile: 'Karthik & Divya, combined income ₹7.2L/yr, buying a 2-BHK flat.',
        outcome: 'Qualifies under MIG Interest Subsidy track on the first ₹8L loan.',
        takeaway: 'Ask your lending bank to tag the loan under PMAY-U 2.0 ISS right after sanction.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'pmay-step-1',
        title: 'Choose Vertical (BLC vs Interest Subsidy)',
        channel: 'pmaymis.gov.in',
        timeline: '15 minutes',
        detail: 'Pick self-construction or bank-loan interest subsidy track.',
      ),
      SchemeStep(
        id: 'pmay-step-2',
        title: 'Submit Application & Geo-Tag Proof',
        channel: 'Municipal Office / Bank',
        timeline: 'Day 2–7',
        detail: 'Keep field verification photos ready for stage releases.',
      ),
    ],
    tags: ['housing', 'home', 'loan', 'subsidy', 'urban'],
  ),
  GovernmentScheme(
    id: 'pm-svanidhi-vendor-credit',
    title: 'PM SVANidhi Street Vendor Micro-Credit',
    shortCode: 'SVANIDHI',
    category: SchemeCategory.employment,
    ministry: 'Ministry of Housing & Urban Affairs',
    benefitHighlight: '₹10k → ₹20k → ₹50k collateral-free loan',
    benefits: [
      'Progressive collateral-free working capital: ₹10,000 (Tranche 1) → ₹20,000 → ₹50,000.',
      '7% annual interest subsidy credited quarterly on timely repayment.',
      'Up to ₹1,200/year digital cashback on UPI merchant transactions.',
    ],
    overview:
        'Provides progressive working-capital loans with 7% interest subsidy and digital UPI cashback rewards for urban street vendors.',
    applicationMode: 'PM SVANidhi Portal / CSC / Bank',
    deadlineInfo: 'Open year-round',
    helpline: '1800-11-1979',
    verifiedDate: '29 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'PM SVANidhi Official Portal',
        url: 'https://pmsvanidhi.mohua.gov.in',
      ),
    ],
    eligibility: [
      'Street vendor holding Certificate of Vending or municipal Letter of Recommendation.',
      'No collateral or guarantor required.',
    ],
    documents: [
      SchemeDocument(
        id: 'sva-doc-vending',
        label: 'Certificate of Vending or Municipal LoR',
        requiredDoc: true,
        hint: 'Request Letter of Recommendation from Town Vending Committee if unsurveyed.',
        example: 'Example: ULB Letter of Recommendation #LOR-2026-883.',
      ),
      SchemeDocument(
        id: 'sva-doc-aadhaar',
        label: 'Aadhaar & Bank UPI QR',
        requiredDoc: true,
        hint: 'Used for e-KYC and ₹100/month digital cashback.',
        example: 'Example: Merchant UPI QR linked to vendor savings account.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'Vegetable Cart Vendor Working Capital',
        profile: 'Farida, 36, sells produce near bus stand with vendor ID.',
        outcome: 'Receives ₹10,000 working capital at 7% interest subsidy + UPI cashback.',
        takeaway: 'Use merchant UPI QR for daily sales to earn monthly cashback.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'sva-step-1',
        title: 'Verify Vendor ID or Request Municipal LoR',
        channel: 'pmsvanidhi.mohua.gov.in',
        timeline: 'Day 1–5',
        detail: 'Confirm survey listing or apply online for LoR.',
      ),
      SchemeStep(
        id: 'sva-step-2',
        title: 'Select Bank & Submit Loan Request',
        channel: 'Portal / CSC',
        timeline: 'Day 6',
        detail: 'Pick nearby bank branch and upload vendor certificate.',
      ),
    ],
    tags: ['vendor', 'loan', 'microcredit', 'business', 'upi'],
    isPopular: true,
  ),
  GovernmentScheme(
    id: 'sukanya-girl-education-savings',
    title: 'Sukanya Samriddhi Girl Child Savings Plan',
    shortCode: 'SSY',
    category: SchemeCategory.welfare,
    ministry: 'Ministry of Finance / India Post & Banks',
    benefitHighlight: '8.2% tax-free compound interest',
    benefits: [
      'High sovereign-backed interest rate (8.2% p.a. compounded annually) with EEE tax exemption.',
      'Allows 50% partial withdrawal once the girl child turns 18 for higher education.',
    ],
    overview:
        'Long-term sovereign-backed savings account for girls under age 10, building a dedicated higher-education and adulthood fund.',
    applicationMode: 'Post Office or Authorized Bank Branch',
    deadlineInfo: 'Before girl child turns 10',
    helpline: '1800-266-6868',
    verifiedDate: '26 Dec 2026',
    officialLinks: [
      SchemeLink(
        label: 'India Post — Sukanya Samriddhi Account',
        url: 'https://www.indiapost.gov.in',
      ),
    ],
    eligibility: [
      'Opened by guardian for a girl child under 10 years of age.',
      'Annual deposit between ₹250 and ₹1,50,000.',
    ],
    documents: [
      SchemeDocument(
        id: 'ssy-doc-birth',
        label: 'Girl Child Birth Certificate',
        requiredDoc: true,
        hint: 'Issued by Municipal Authority or Hospital Registrar.',
        example: 'Example: Digital Municipal Birth Certificate.',
      ),
      SchemeDocument(
        id: 'ssy-doc-guardian',
        label: 'Guardian Aadhaar & PAN',
        requiredDoc: true,
        hint: 'KYC proof of parent/guardian opening the account.',
        example: 'Example: Parent Aadhaar + PAN + 2 passport photos.',
      ),
    ],
    examples: [
      SchemeExample(
        title: 'Monthly ₹2,000 Education Savings Habit',
        profile: 'Parents of 4-year-old Ananya save ₹24,000/yr.',
        outcome: 'Builds tax-free education fund with 50% withdrawal allowed at age 18.',
        takeaway: 'Set an annual standing instruction before March 31 so the account stays active.',
      ),
    ],
    nextSteps: [
      SchemeStep(
        id: 'ssy-step-1',
        title: 'Gather Birth Certificate & Guardian KYC',
        channel: 'Home Checklist',
        timeline: 'Day 1',
        detail: 'Prepare photocopies of birth certificate, Aadhaar, and PAN.',
      ),
      SchemeStep(
        id: 'ssy-step-2',
        title: 'Open Account with Initial Deposit (₹250+)',
        channel: 'Post Office / Bank Branch',
        timeline: '30 minutes',
        detail: 'Submit Form-1 and collect your passbook.',
      ),
    ],
    tags: ['girl child', 'savings', 'post office', 'education', 'welfare'],
  ),
];
