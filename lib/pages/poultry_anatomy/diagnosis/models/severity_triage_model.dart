class SeverityLevelModel {
  final String id;
  final String name;
  final int minScore;
  final int maxScore;
  final String meaning;

  const SeverityLevelModel({
    required this.id,
    required this.name,
    required this.minScore,
    required this.maxScore,
    required this.meaning,
  });

  factory SeverityLevelModel.fromJson(Map<String, dynamic> json) {
    final range = json['score_range'] as Map<String, dynamic>? ?? {};
    return SeverityLevelModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      minScore: (range['min'] as num?)?.toInt() ?? 0,
      maxScore: (range['max'] as num?)?.toInt() ?? 100,
      meaning: json['meaning'] as String? ?? '',
    );
  }
}

class TriageRuleModel {
  final String id;
  final String title;
  final String trigger;
  final int severityBoost;
  final String minimumLevel;
  final List<String> probableDiseases;
  final List<String> followUpQuestions;

  const TriageRuleModel({
    required this.id,
    required this.title,
    required this.trigger,
    required this.severityBoost,
    required this.minimumLevel,
    required this.probableDiseases,
    required this.followUpQuestions,
  });

  factory TriageRuleModel.fromJson(Map<String, dynamic> json) {
    return TriageRuleModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      trigger: json['trigger'] as String? ?? '',
      severityBoost: (json['severity_boost'] as num?)?.toInt() ?? 0,
      minimumLevel: json['minimum_level'] as String? ?? 'low',
      probableDiseases: (json['probable_diseases'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      followUpQuestions: (json['follow_up_questions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class SeverityDisplayRuleModel {
  final String label;
  final String message;
  final bool showFirst;

  const SeverityDisplayRuleModel({
    required this.label,
    required this.message,
    required this.showFirst,
  });

  factory SeverityDisplayRuleModel.fromJson(Map<String, dynamic> json) {
    return SeverityDisplayRuleModel(
      label: json['label'] as String? ?? '',
      message: json['message'] as String? ?? '',
      showFirst: json['show_first'] as bool? ?? false,
    );
  }
}

class SeverityTriageModel {
  final List<SeverityLevelModel> levels;
  final List<TriageRuleModel> rules;
  final Map<String, SeverityDisplayRuleModel> displayRules;

  const SeverityTriageModel({
    required this.levels,
    required this.rules,
    required this.displayRules,
  });

  factory SeverityTriageModel.fromJson(Map<String, dynamic> json) {
    final displayData = json['display_rules'] as Map<String, dynamic>? ?? {};
    return SeverityTriageModel(
      levels: (json['severity_levels'] as List<dynamic>?)
              ?.map((e) => SeverityLevelModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      rules: (json['triage_rules'] as List<dynamic>?)
              ?.map((e) => TriageRuleModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      displayRules: displayData.map(
        (key, value) => MapEntry(
          key,
          SeverityDisplayRuleModel.fromJson(value as Map<String, dynamic>),
        ),
      ),
    );
  }

  SeverityLevelModel? levelForScore(int score) {
    for (final level in levels) {
      if (score >= level.minScore && score <= level.maxScore) return level;
    }
    return levels.isEmpty ? null : levels.last;
  }

  SeverityDisplayRuleModel? displayForLevel(String levelId) {
    return displayRules[levelId];
  }
}

class SeverityAssessment {
  final int score;
  final SeverityLevelModel level;
  final SeverityDisplayRuleModel? displayRule;
  final List<TriageRuleModel> matchedRules;

  const SeverityAssessment({
    required this.score,
    required this.level,
    required this.displayRule,
    required this.matchedRules,
  });
}
