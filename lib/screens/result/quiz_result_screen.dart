import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/result_model.dart';
import '../../routes/app_router.dart';

class QuizResultScreen extends StatelessWidget {
  final DetailedResultModel result;
  const QuizResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final s = result.summary;
    final passed = s.isPassed;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      passed ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                      size: 64,
                      color: passed ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      passed ? 'Congratulations! You Passed' : 'Keep Practicing!',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${s.percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: passed ? AppColors.success : AppColors.error,
                      ),
                    ),
                    Text('Marks: ${s.obtainedMarks} / ${s.totalMarks}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _RowStat(label: 'Total Questions', value: '${s.totalQuestions}'),
                    _RowStat(label: 'Correct Answers', value: '${s.correctCount}', color: AppColors.success),
                    _RowStat(label: 'Incorrect Answers', value: '${s.incorrectCount}', color: AppColors.error),
                    _RowStat(label: 'Unattempted', value: '${s.unattemptedCount}', color: AppColors.warning),
                    _RowStat(label: 'Time Taken', value: Formatters.durationLabel(s.timeTakenSeconds)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.detailedResult,
                arguments: s.id,
              ),
              icon: const Icon(Icons.fact_check_rounded),
              label: const Text('Review Answers'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.mainShell, (_) => false),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _RowStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
