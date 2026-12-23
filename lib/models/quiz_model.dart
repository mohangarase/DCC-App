import 'result_model.dart';

class QuizModel {
  final String id;
  final String title;
  final String description;
  final String instructions;
  final String categoryId;
  final String categoryName;
  final int totalQuestions;
  final int totalMarks;
  final int passingMarks;
  final int durationMinutes;
  final String attemptStatus;
  final ResultSummaryModel? resultSummary;

  QuizModel({
    required this.id,
    required this.title,
    required this.description,
    this.instructions = '',
    required this.categoryId,
    this.categoryName = '',
    required this.totalQuestions,
    required this.totalMarks,
    required this.passingMarks,
    required this.durationMinutes,
    this.attemptStatus = 'not_started',
    this.resultSummary,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final cat = json['categoryId'];
    String catId = '';
    String catName = '';
    if (cat is Map<String, dynamic>) {
      catId = (cat['_id'] ?? '').toString();
      catName = (cat['name'] ?? '').toString();
    } else if (cat != null) {
      catId = cat.toString();
    }

    return QuizModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      instructions: (json['instructions'] ?? '').toString(),
      categoryId: catId,
      categoryName: catName,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
      passingMarks: (json['passingMarks'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 10,
      attemptStatus: (json['attemptStatus'] ?? 'not_started').toString(),
      resultSummary: json['resultSummary'] is Map<String, dynamic>
          ? ResultSummaryModel.fromJson(json['resultSummary'] as Map<String, dynamic>)
          : null,
    );
  }
}
