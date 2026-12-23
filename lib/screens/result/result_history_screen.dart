import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class ResultHistoryScreen extends ConsumerWidget {
  const ResultHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(resultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Result History')),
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

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('${results.length}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const Text('Completed'),
                          ],
                        ),
                        Column(
                          children: [
                            Text('${avg.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const Text('Average Score'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...results.asMap().entries.map(
                  (entry) {
                    final r = entry.value;
                    return FadeSlideIn(
                      index: entry.key,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.detailedResult, arguments: r.id),
                          title: Text(r.quizTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${Formatters.dateTime(r.submittedAt)} • ${Formatters.durationLabel(r.timeTakenSeconds)}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${r.obtainedMarks}/${r.totalMarks} (${r.percentage.toStringAsFixed(0)}%)',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                r.isPassed ? 'PASS' : 'FAIL',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: r.isPassed ? AppColors.success : AppColors.error,
                                ),
                              ),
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
