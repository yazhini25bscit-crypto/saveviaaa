import '../models/scheme.dart';

enum CitizenOccupation {
  student,
  farmer,
  streetVendor,
  smallBusiness,
  salaried,
  seniorRetired,
  parentGuardian,
}

class EligibilityProfile {
  final int age;
  final int annualIncome;
  final CitizenOccupation occupation;
  final String state;

  const EligibilityProfile({
    required this.age,
    required this.annualIncome,
    required this.occupation,
    required this.state,
  });
}

class EligibilityEvaluation {
  final GovernmentScheme scheme;
  final bool eligible;
  final String reason;

  const EligibilityEvaluation({
    required this.scheme,
    required this.eligible,
    required this.reason,
  });
}

class EligibilityEngine {
  static const List<String> states = [
    'All India (Central)',
    'Tamil Nadu',
    'Maharashtra',
    'Karnataka',
    'Delhi',
    'Uttar Pradesh',
    'Kerala',
    'Other State / UT',
  ];

  static List<EligibilityEvaluation> evaluateAll(
    List<GovernmentScheme> schemes,
    EligibilityProfile profile,
  ) {
    final results = schemes.map((s) => evaluate(s, profile)).toList();
    results.sort((a, b) {
      if (a.eligible == b.eligible) return 0;
      return a.eligible ? -1 : 1;
    });
    return results;
  }

  static EligibilityEvaluation evaluate(
    GovernmentScheme scheme,
    EligibilityProfile profile,
  ) {
    final stateNote = profile.state == 'All India (Central)'
        ? 'Central scheme portal'
        : 'Available in ${profile.state}';

    switch (scheme.id) {
      case 'post-matric-scholarship':
        final okOcc = profile.occupation == CitizenOccupation.student;
        final okAge = profile.age >= 15 && profile.age <= 35;
        final okInc = profile.annualIncome <= 250000;
        final ok = okOcc && okAge && okInc;
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: ok
              ? 'Matches Student profile (age ${profile.age}, income ≤ ₹2.5L) • $stateNote'
              : 'Requires Student occupation, age 15–35, and annual income ≤ ₹2,50,000.',
        );

      case 'ayushman-health-cover':
        final seniorAuto = profile.age >= 70;
        final lowIncome = profile.annualIncome <= 300000;
        final ok = seniorAuto || lowIncome;
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: seniorAuto
              ? 'Eligible for 70+ Vaya Vandana senior health cover (no income cap) • $stateNote'
              : lowIncome
                  ? 'Qualifies under low-income household bracket (≤ ₹3L/yr) • $stateNote'
                  : 'Requires age 70+ or eligible low-income Ration Card / SECC household.',
        );

      case 'pm-kisan-income-support':
        final ok = profile.occupation == CitizenOccupation.farmer && profile.age >= 18;
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: ok
              ? 'Matches adult landholding Farmer profile • $stateNote'
              : 'Intended for adult Farmers (age 18+) with cultivable land records.',
        );

      case 'pmay-urban-housing':
        final okAge = profile.age >= 18;
        final okInc = profile.annualIncome <= 900000;
        final ok = okAge && okInc;
        final slab = profile.annualIncome <= 300000
            ? 'EWS (≤₹3L)'
            : profile.annualIncome <= 600000
                ? 'LIG (≤₹6L)'
                : 'MIG (≤₹9L)';
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: ok
              ? 'Qualifies under $slab urban housing bracket (first pucca home) • $stateNote'
              : 'Requires age 18+ and annual household income ≤ ₹9,00,000.',
        );

      case 'pm-svanidhi-vendor-credit':
        final ok = profile.age >= 18 &&
            (profile.occupation == CitizenOccupation.streetVendor ||
                profile.occupation == CitizenOccupation.smallBusiness);
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: ok
              ? 'Matches Street Vendor / micro-enterprise profile • $stateNote'
              : 'Designed for Street Vendors / urban micro-vendors aged 18+.',
        );

      case 'sukanya-girl-education-savings':
        final ok = profile.age < 10 ||
            profile.occupation == CitizenOccupation.parentGuardian;
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: ok,
          reason: ok
              ? 'Eligible for girl child below age 10 or Parent/Guardian account • $stateNote'
              : 'For a girl child under 10 years (opened by a parent/guardian).',
        );

      default:
        return EligibilityEvaluation(
          scheme: scheme,
          eligible: true,
          reason: 'Review scheme rules for ${profile.state}.',
        );
    }
  }
}
