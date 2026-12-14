class SavedStudyRecord {
  final String title;
  final String category;
  final String summary;
  final String createdAt;
  final double estUsd;

  const SavedStudyRecord({
    required this.title,
    required this.category,
    required this.summary,
    required this.createdAt,
    this.estUsd = 0,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'summary': summary,
        'createdAt': createdAt,
        'estUsd': estUsd,
      };

  factory SavedStudyRecord.fromJson(Map<String, dynamic> json) {
    return SavedStudyRecord(
      title: (json['title'] as String?) ?? 'دراسة محفوظة',
      category: (json['category'] as String?) ?? 'عام',
      summary: (json['summary'] as String?) ?? '',
      createdAt: (json['createdAt'] as String?) ?? '',
      estUsd: (json['estUsd'] as num?)?.toDouble() ?? 0,
    );
  }
}

class HomeApplianceItem {
  String name;
  String emoji;
  double watts;
  int count;
  double dayHours;
  double nightHours;

  HomeApplianceItem({
    required this.name,
    required this.emoji,
    required this.watts,
    required this.count,
    required this.dayHours,
    required this.nightHours,
  });

  double get dayWh => watts * count * dayHours;
  double get nightWh => watts * count * nightHours;
  double get totalWh => dayWh + nightWh;
}

class InstructionTopicItem {
  final String cat;
  final String icon;
  final String title;
  final String sub;
  final String body;

  const InstructionTopicItem({
    required this.cat,
    required this.icon,
    required this.title,
    required this.sub,
    required this.body,
  });
}
