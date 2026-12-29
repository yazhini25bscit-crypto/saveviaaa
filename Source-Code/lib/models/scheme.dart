enum SchemeCategory {
  education,
  healthcare,
  agriculture,
  housing,
  employment,
  welfare,
}

enum BookmarkStage {
  saved,
  preparing,
  ready,
  submitted,
}

enum SearchScope {
  all,
  name,
  category,
  department,
  keywords,
}

class SchemeDocument {
  final String id;
  final String label;
  final bool requiredDoc;
  final String hint;
  final String example;

  const SchemeDocument({
    required this.id,
    required this.label,
    required this.requiredDoc,
    required this.hint,
    required this.example,
  });
}

class SchemeExample {
  final String title;
  final String profile;
  final String outcome;
  final String takeaway;

  const SchemeExample({
    required this.title,
    required this.profile,
    required this.outcome,
    required this.takeaway,
  });
}

class SchemeStep {
  final String id;
  final String title;
  final String channel;
  final String timeline;
  final String detail;
  final String? portalUrl;

  const SchemeStep({
    required this.id,
    required this.title,
    required this.channel,
    required this.timeline,
    required this.detail,
    this.portalUrl,
  });
}

class SchemeLink {
  final String label;
  final String url;

  const SchemeLink({
    required this.label,
    required this.url,
  });
}

class GovernmentScheme {
  final String id;
  final String title;
  final String shortCode;
  final SchemeCategory category;
  final String ministry;
  final String benefitHighlight;
  final List<String> benefits;
  final String overview;
  final String applicationMode;
  final String deadlineInfo;
  final String helpline;
  final String verifiedDate;
  final List<SchemeLink> officialLinks;
  final List<String> eligibility;
  final List<SchemeDocument> documents;
  final List<SchemeExample> examples;
  final List<SchemeStep> nextSteps;
  final List<String> tags;
  final bool isPopular;

  const GovernmentScheme({
    required this.id,
    required this.title,
    required this.shortCode,
    required this.category,
    required this.ministry,
    required this.benefitHighlight,
    required this.benefits,
    required this.overview,
    required this.applicationMode,
    required this.deadlineInfo,
    required this.helpline,
    required this.verifiedDate,
    required this.officialLinks,
    required this.eligibility,
    required this.documents,
    required this.examples,
    required this.nextSteps,
    required this.tags,
    this.isPopular = false,
  });
}

class BookmarkRecord {
  final String schemeId;
  final BookmarkStage stage;
  final String note;
  final DateTime updatedAt;

  const BookmarkRecord({
    required this.schemeId,
    required this.stage,
    required this.note,
    required this.updatedAt,
  });

  BookmarkRecord copyWith({
    BookmarkStage? stage,
    String? note,
    DateTime? updatedAt,
  }) {
    return BookmarkRecord(
      schemeId: schemeId,
      stage: stage ?? this.stage,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemeId': schemeId,
        'stage': stage.name,
        'note': note,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BookmarkRecord.fromJson(Map<String, dynamic> json) {
    final stageName = json['stage'] as String? ?? 'saved';
    final stage = BookmarkStage.values.firstWhere(
      (s) => s.name == stageName,
      orElse: () => BookmarkStage.saved,
    );
    return BookmarkRecord(
      schemeId: json['schemeId'] as String? ?? '',
      stage: stage,
      note: json['note'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class ActivityLogItem {
  final String id;
  final String schemeId;
  final String message;
  final DateTime timestamp;

  const ActivityLogItem({
    required this.id,
    required this.schemeId,
    required this.message,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'schemeId': schemeId,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityLogItem.fromJson(Map<String, dynamic> json) {
    return ActivityLogItem(
      id: json['id'] as String? ?? '',
      schemeId: json['schemeId'] as String? ?? '',
      message: json['message'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
