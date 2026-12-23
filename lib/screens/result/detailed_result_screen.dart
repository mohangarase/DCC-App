import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class DetailedResultScreen extends ConsumerWidget {
  final String resultId;
  const DetailedResultScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(resultDetailProvider(resultId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detailed Result Review')),
      body: detailAsync.when(
        loading: () => const LoadingView(message: 'Loading answer review...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(resultDetailProvider(resultId)),
        ),
        data: (detail) {
          final s = detail.summary;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.quizTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(
                        'Score: ${s.obtainedMarks}/${s.totalMarks} (${s.percentage.toStringAsFixed(1)}%) • ${s.isPassed ? "PASSED" : "FAILED"}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: s.isPassed ? AppColors.success : AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Correct: ${s.correctCount} | Wrong: ${s.incorrectCount} | Unattempted: ${s.unattemptedCount} | Time: ${Formatters.durationLabel(s.timeTakenSeconds)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(detail.questionReviews.length, (idx) {
                final qr = detail.questionReviews[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${idx + 1}. ${qr.questionText}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(qr.options.length, (oIdx) {
                          final isCorrect = oIdx == qr.correctOptionIndex;
                          final isSelected = oIdx == qr.selectedOptionIndex;
                          Color? bg;
                          if (isCorrect) {
                            bg = AppColors.success.withValues(alpha: 0.14);
                          } else if (isSelected && !isCorrect) {
                            bg = AppColors.error.withValues(alpha: 0.14);
                          }

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isCorrect
                                    ? AppColors.success
                                    : (isSelected ? AppColors.error : Theme.of(context).dividerColor),
                              ),
                            ),
                            child: Text(
                              '${String.fromCharCode(65 + oIdx)}. ${qr.options[oIdx]}'
                              '${isCorrect ? " (Correct)" : isSelected ? " (Your Answer)" : ""}',
                            ),
                          );
                        }),
                        if (qr.explanation.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Explanation: ${qr.explanation}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
