import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizListScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? categoryName;

  const QuizListScreen({super.key, this.categoryId, this.categoryName});

  @override
  ConsumerState<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends ConsumerState<QuizListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  late String? _activeCatId;

  @override
  void initState() {
    super.initState();
    _activeCatId = widget.categoryId;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final quizzesAsync = ref.watch(quizzesProvider(_activeCatId));
    final qText = _searchCtrl.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName ?? 'Online MCQ Quizzes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: SearchFilterField(
              controller: _searchCtrl,
              hintText: 'Search quizzes by title or topic...',
              onChanged: (_) => setState(() {}),
            ),
          ),
          catsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (cats) => SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _activeCatId == null,
                      onSelected: (_) => setState(() => _activeCatId = null),
                    ),
                  ),
                  ...cats.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _activeCatId == c.id,
                        onSelected: (_) => setState(() => _activeCatId = c.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(quizzesProvider(_activeCatId).future),
              child: quizzesAsync.when(
                loading: () => const LoadingView(message: 'Loading quizzes...'),
                error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(quizzesProvider(_activeCatId)),
                ),
                data: (allQuizzes) {
                  final quizzes = qText.isEmpty
                      ? allQuizzes
                      : allQuizzes
                          .where((q) =>
                              q.title.toLowerCase().contains(qText) ||
                              q.description.toLowerCase().contains(qText) ||
                              q.categoryName.toLowerCase().contains(qText))
                          .toList();

                  if (quizzes.isEmpty) {
                    return const EmptyView(
                      icon: Icons.quiz_outlined,
                      title: 'No quizzes found',
                      subtitle: 'Try another category or search term.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: quizzes.length,
                    itemBuilder: (_, idx) {
                      final q = quizzes[idx];
                      final isCompleted =
                          q.attemptStatus == 'submitted' || q.attemptStatus == 'auto_submitted';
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
                                    SoftPill(
                                      text: q.categoryName.isEmpty ? 'Quiz' : q.categoryName,
                                      color: AppColors.primary,
                                    ),
                                    SoftPill(
                                      text: '${q.durationMinutes} min',
                                      color: AppColors.secondary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  q.title,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                                if (q.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(q.description, style: Theme.of(context).textTheme.bodySmall),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      '${q.totalQuestions} Qs • ${q.totalMarks} Marks • Pass ${q.passingMarks}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const Spacer(),
                                    if (isCompleted && q.resultSummary != null)
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 38),
                                        ),
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.detailedResult,
                                          arguments: q.resultSummary!.id,
                                        ),
                                        child: Text(
                                            'Score: ${q.resultSummary!.percentage.toStringAsFixed(0)}%'),
                                      )
                                    else
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                            backgroundColor: AppColors.primary),
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.quizInstructions,
                                          arguments: q.id,
                                        ),
                                        child: Text(
                                            q.attemptStatus == 'in_progress' ? 'Resume' : 'Start Quiz'),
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
          ),
        ],
      ),
    );
  }
}
