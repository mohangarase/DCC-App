class QuestionModel {
  final String id;
  final String questionText;
  final List<String> options;
  final int marks;

  QuestionModel({
    required this.id,
    required this.questionText,
    required this.options,
    this.marks = 1,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      questionText: (json['questionText'] ?? '').toString(),
      options: (json['options'] as List? ?? []).map((e) => e.toString()).toList(),
      marks: (json['marks'] as num?)?.toInt() ?? 1,
    );
  }
}

class QuizStartSession {
  final bool expired;
  final String? expiredResultId;
  final String attemptId;
  final String quizTitle;
  final int remainingSeconds;
  final List<QuestionModel> questions;
  final Map<String, int> savedAnswers;
  final Map<String, bool> savedMarks;

  QuizStartSession({
    this.expired = false,
    this.expiredResultId,
    required this.attemptId,
    required this.quizTitle,
    required this.remainingSeconds,
    required this.questions,
    this.savedAnswers = const {},
    this.savedMarks = const {},
  });

  factory QuizStartSession.fromJson(Map<String, dynamic> json) {
    if (json['expired'] == true) {
      return QuizStartSession(
        expired: true,
        expiredResultId: json['resultId']?.toString(),
        attemptId: '',
        quizTitle: '',
        remainingSeconds: 0,
        questions: const [],
      );
    }

    final savedAnswers = <String, int>{};
    final savedMarks = <String, bool>{};
    for (final item in (json['savedAnswers'] as List? ?? [])) {
      if (item is Map<String, dynamic>) {
        final qId = item['questionId']?.toString() ?? '';
        if (item['selectedOptionIndex'] is int) {
          savedAnswers[qId] = item['selectedOptionIndex'] as int;
        }
        if (item['markedForReview'] == true) {
          savedMarks[qId] = true;
        }
      }
    }

    final quiz = json['quiz'] as Map<String, dynamic>? ?? {};

    return QuizStartSession(
      attemptId: (json['attemptId'] ?? '').toString(),
      quizTitle: (quiz['title'] ?? '').toString(),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt() ?? 0,
      questions: (json['questions'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(QuestionModel.fromJson)
          .toList(),
      savedAnswers: savedAnswers,
      savedMarks: savedMarks,
    );
  }
}
