import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizListScreen extends ConsumerWidget {
  final String? categoryId;
  final String? categoryName;

  const QuizListScreen({super.key, this.categoryId, this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizzesAsync = ref.watch(quizzesProvider(categoryId));

    return Scaffold(
      appBar: AppBar(title: Text(categoryName ?? 'Available Quizzes')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(quizzesProvider(categoryId).future),
        child: quizzesAsync.when(
          loading: () => const LoadingView(message: 'Loading quizzes...'),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(quizzesProvider(categoryId)),
          ),
          data: (quizzes) {
            if (quizzes.isEmpty) {
              return const EmptyView(
                icon: Icons.quiz_outlined,
                title: 'No quizzes found',
                subtitle: 'Check back soon for new quizzes in this category.',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: quizzes.length,
              itemBuilder: (_, idx) {
                final q = quizzes[idx];
                final isCompleted = q.attemptStatus == 'submitted' || q.attemptStatus == 'auto_submitted';
                return FadeSlideIn(
                  index: idx,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(
                              label: Text(q.categoryName.isEmpty ? 'Quiz' : q.categoryName),
                              visualDensity: VisualDensity.compact,
                            ),
                            Text(
                              '${q.durationMinutes} min',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(q.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(q.description, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text('${q.totalQuestions} Qs • ${q.totalMarks} Marks • Pass: ${q.passingMarks}'),
                            const Spacer(),
                            if (isCompleted && q.resultSummary != null)
                              OutlinedButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.detailedResult,
                                  arguments: q.resultSummary!.id,
                                ),
                                child: Text('Score: ${q.resultSummary!.percentage.toStringAsFixed(0)}%'),
                              )
                            else
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.quizInstructions,
                                  arguments: q.id,
                                ),
                                child: Text(q.attemptStatus == 'in_progress' ? 'Resume' : 'Start Quiz'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
