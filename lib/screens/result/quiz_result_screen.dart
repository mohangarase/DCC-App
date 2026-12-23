import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../models/result_model.dart';
import '../../routes/app_router.dart';

class QuizResultScreen extends StatelessWidget {
  final DetailedResultModel result;
  const QuizResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final s = result.summary;
    final passed = s.isPassed;
    final accentColor = passed ? AppColors.success : AppColors.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideIn(
              index: 0,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        passed ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                        size: 56,
                        color: accentColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        passed ? 'Congratulations! You Passed' : 'Keep Practicing!',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 18),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: s.percentage),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, val, _) => Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                value: (val / 100).clamp(0.0, 1.0),
                                strokeWidth: 10,
                                backgroundColor: accentColor.withValues(alpha: 0.14),
                                color: accentColor,
                              ),
                            ),
                            Text(
                              '${val.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Marks: ${s.obtainedMarks} / ${s.totalMarks}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              index: 1,
              child: Card(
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
            ),
            const SizedBox(height: 20),
            FadeSlideIn(
              index: 2,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.detailedResult,
                  arguments: s.id,
                ),
                icon: const Icon(Icons.fact_check_rounded),
                label: const Text('Review Answers'),
              ),
            ),
            const SizedBox(height: 10),
            FadeSlideIn(
              index: 3,
              child: OutlinedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.mainShell, (_) => false),
                child: const Text('Back to Home'),
              ),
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
