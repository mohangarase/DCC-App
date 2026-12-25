class TypingParagraphModel {
  final String id;
  final String title;
  final String language;
  final String difficulty;
  final String category;
  final String content;

  TypingParagraphModel({
    required this.id,
    required this.title,
    this.language = 'english',
    this.difficulty = 'medium',
    this.category = 'General',
    required this.content,
  });

  factory TypingParagraphModel.fromJson(Map<String, dynamic> json) {
    return TypingParagraphModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      language: (json['language'] ?? 'english').toString(),
      difficulty: (json['difficulty'] ?? 'medium').toString(),
      category: (json['category'] ?? 'General').toString(),
      content: (json['content'] ?? '').toString(),
    );
  }
}

class TypingResultModel {
  final String id;
  final String paragraphTitle;
  final String language;
  final int durationMinutes;
  final int timeTakenSeconds;
  final double grossWpm;
  final double netWpm;
  final double accuracy;
  final int totalMistakes;
  final int backspaceCount;
  final DateTime? submittedAt;

  TypingResultModel({
    required this.id,
    this.paragraphTitle = '',
    this.language = 'english',
    required this.durationMinutes,
    required this.timeTakenSeconds,
    required this.grossWpm,
    required this.netWpm,
    required this.accuracy,
    required this.totalMistakes,
    this.backspaceCount = 0,
    this.submittedAt,
  });

  factory TypingResultModel.fromJson(Map<String, dynamic> json) {
    final p = json['paragraphId'];
    final pTitle = p is Map<String, dynamic> ? (p['title'] ?? '').toString() : '';
    final pLang = p is Map<String, dynamic> ? (p['language'] ?? 'english').toString() : 'english';

    return TypingResultModel(
      id: (json['_id'] ?? '').toString(),
      paragraphTitle: pTitle,
      language: pLang,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 5,
      timeTakenSeconds: (json['timeTakenSeconds'] as num?)?.toInt() ?? 0,
      grossWpm: (json['grossWpm'] as num?)?.toDouble() ?? 0,
      netWpm: (json['netWpm'] as num?)?.toDouble() ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      totalMistakes: (json['totalMistakes'] as num?)?.toInt() ?? 0,
      backspaceCount: (json['backspaceCount'] as num?)?.toInt() ?? 0,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())
          : null,
    );
  }
}
