import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizInstructionsScreen extends ConsumerWidget {
  final String quizId;
  const QuizInstructionsScreen({super.key, required this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizAsync = ref.watch(quizDetailProvider(quizId));

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Instructions')),
      body: quizAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(quizDetailProvider(quizId)),
        ),
        data: (quiz) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quiz.categoryName, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(quiz.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(quiz.description),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _InfoMetric(label: 'Questions', value: '${quiz.totalQuestions}'),
                          _InfoMetric(label: 'Total Marks', value: '${quiz.totalMarks}'),
                          _InfoMetric(label: 'Pass Marks', value: '${quiz.passingMarks}'),
                          _InfoMetric(label: 'Duration', value: '${quiz.durationMinutes}m'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Rules & Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(quiz.instructions),
                      const SizedBox(height: 8),
                      const Text('• Each question has 4 options with 1 correct answer.'),
                      const Text('• You can mark questions for review before final submission.'),
                      const Text('• The quiz automatically submits when the countdown ends.'),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.leaderboard,
                        arguments: quiz.id,
                      ),
                      child: const Text('Leaderboard'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: quiz.resultSummary != null
                          ? () => Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.detailedResult,
                                arguments: quiz.resultSummary!.id,
                              )
                          : () => Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.quizPlaying,
                                arguments: quiz.id,
                              ),
                      child: Text(quiz.resultSummary != null ? 'View Result' : 'Start Quiz'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoMetric extends StatelessWidget {
  final String label;
  final String value;
  const _InfoMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
