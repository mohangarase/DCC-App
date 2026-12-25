import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class ResultHistoryScreen extends ConsumerWidget {
  const ResultHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(resultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Results')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(resultsProvider.future),
        child: resultsAsync.when(
          loading: () => const LoadingView(message: 'Loading results...'),
          error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(resultsProvider)),
          data: (results) {
            if (results.isEmpty) {
              return const EmptyView(
                icon: Icons.assessment_outlined,
                title: 'No quiz results yet',
                subtitle: 'Attempt quizzes to track your scores over time.',
              );
            }

            final avg = results.fold<double>(0, (sum, r) => sum + r.percentage) / results.length;
            final passedCount = results.where((r) => r.isPassed).length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StudentHeroBanner(
                  badgeText: 'Performance Analytics',
                  title: '$passedCount of ${results.length} Passed',
                  subtitle: 'Tap any attempt below to review answers & explanations.',
                  trailing: ScoreProgressRing(percentage: avg, label: 'Avg'),
                ),
                const SizedBox(height: 16),
                ...results.asMap().entries.map(
                  (entry) {
                    final r = entry.value;
                    final color = r.isPassed ? AppColors.success : AppColors.error;
                    return FadeSlideIn(
                      index: entry.key,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.detailedResult, arguments: r.id),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(
                              r.isPassed ? Icons.emoji_events_rounded : Icons.refresh_rounded,
                              color: color,
                            ),
                          ),
                          title: Text(r.quizTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${Formatters.dateTime(r.submittedAt)} • ${Formatters.durationLabel(r.timeTakenSeconds)}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${r.obtainedMarks}/${r.totalMarks} (${r.percentage.toStringAsFixed(0)}%)',
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              SoftPill(text: r.isPassed ? 'PASS' : 'FAIL', color: color),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
