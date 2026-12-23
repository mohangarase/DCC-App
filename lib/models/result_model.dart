class ResultSummaryModel {
  final String id;
  final String quizId;
  final String quizTitle;
  final String categoryName;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int unattemptedCount;
  final int totalMarks;
  final int obtainedMarks;
  final double percentage;
  final bool isPassed;
  final int timeTakenSeconds;
  final DateTime? submittedAt;

  ResultSummaryModel({
    required this.id,
    required this.quizId,
    this.quizTitle = '',
    this.categoryName = '',
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.unattemptedCount,
    required this.totalMarks,
    required this.obtainedMarks,
    required this.percentage,
    required this.isPassed,
    required this.timeTakenSeconds,
    this.submittedAt,
  });

  factory ResultSummaryModel.fromJson(Map<String, dynamic> json) {
    final quiz = json['quizId'];
    String qId = '';
    String qTitle = '';
    String catName = '';
    if (quiz is Map<String, dynamic>) {
      qId = (quiz['_id'] ?? '').toString();
      qTitle = (quiz['title'] ?? '').toString();
      if (quiz['categoryId'] is Map<String, dynamic>) {
        catName = (quiz['categoryId']['name'] ?? '').toString();
      }
    } else if (quiz != null) {
      qId = quiz.toString();
    }

    return ResultSummaryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      quizId: qId,
      quizTitle: qTitle,
      categoryName: catName,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      incorrectCount: (json['incorrectCount'] as num?)?.toInt() ?? 0,
      unattemptedCount: (json['unattemptedCount'] as num?)?.toInt() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
      obtainedMarks: (json['obtainedMarks'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
      isPassed: json['isPassed'] as bool? ?? false,
      timeTakenSeconds: (json['timeTakenSeconds'] as num?)?.toInt() ?? 0,
      submittedAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt'].toString()) : null,
    );
  }
}

class QuestionReviewModel {
  final String questionText;
  final List<String> options;
  final int? selectedOptionIndex;
  final int correctOptionIndex;
  final bool isCorrect;
  final int marks;
  final int marksAwarded;
  final String explanation;

  QuestionReviewModel({
    required this.questionText,
    required this.options,
    required this.selectedOptionIndex,
    required this.correctOptionIndex,
    required this.isCorrect,
    required this.marks,
    required this.marksAwarded,
    this.explanation = '',
  });

  factory QuestionReviewModel.fromJson(Map<String, dynamic> json) {
    return QuestionReviewModel(
      questionText: (json['questionText'] ?? '').toString(),
      options: (json['options'] as List? ?? []).map((e) => e.toString()).toList(),
      selectedOptionIndex: (json['selectedOptionIndex'] as num?)?.toInt(),
      correctOptionIndex: (json['correctOptionIndex'] as num?)?.toInt() ?? 0,
      isCorrect: json['isCorrect'] as bool? ?? false,
      marks: (json['marks'] as num?)?.toInt() ?? 1,
      marksAwarded: (json['marksAwarded'] as num?)?.toInt() ?? 0,
      explanation: (json['explanation'] ?? '').toString(),
    );
  }
}

class DetailedResultModel {
  final ResultSummaryModel summary;
  final List<QuestionReviewModel> questionReviews;

  DetailedResultModel({
    required this.summary,
    required this.questionReviews,
  });

  factory DetailedResultModel.fromJson(Map<String, dynamic> json) {
    return DetailedResultModel(
      summary: ResultSummaryModel.fromJson(json),
      questionReviews: (json['questionReviews'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(QuestionReviewModel.fromJson)
          .toList(),
    );
  }
}
