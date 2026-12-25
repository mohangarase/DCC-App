import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../models/typing_models.dart';
import '../../providers/app_providers.dart';

class TypingPracticeScreen extends ConsumerStatefulWidget {
  const TypingPracticeScreen({super.key});

  @override
  ConsumerState<TypingPracticeScreen> createState() => _TypingPracticeScreenState();
}

class _TypingPracticeScreenState extends ConsumerState<TypingPracticeScreen> {
  String _langFilter = 'all';

  void _showResultDetailSheet(BuildContext context, TypingResultModel r) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SoftPill(
                  text: r.language.toUpperCase(),
                  color: r.language == 'hindi' ? AppColors.warning : AppColors.primary,
                ),
                const SizedBox(width: 8),
                SoftPill(text: '${r.durationMinutes} min Mode', color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              r.paragraphTitle.isNotEmpty ? r.paragraphTitle : 'Typing Test Report',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (r.submittedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                Formatters.dateTime(r.submittedAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _DetailMetric(label: 'Net WPM', value: r.netWpm.toStringAsFixed(0), color: AppColors.primary),
                _DetailMetric(label: 'Gross WPM', value: r.grossWpm.toStringAsFixed(0), color: AppColors.violet),
                _DetailMetric(label: 'Accuracy', value: '${r.accuracy.toStringAsFixed(1)}%', color: AppColors.success),
                _DetailMetric(label: 'Mistakes', value: '${r.totalMistakes}', color: AppColors.error),
                _DetailMetric(label: 'Backspaces', value: '${r.backspaceCount}', color: AppColors.warning),
                _DetailMetric(label: 'Time Used', value: '${r.timeTakenSeconds}s', color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(typingResultsProvider);
    final parasAsync = ref.watch(typingParagraphsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Typing Reports & Details'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'My Test Reports'),
              Tab(text: 'Practice Passages'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Typing Test Reports (View-Only Details)
            historyAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(typingResultsProvider),
              ),
              data: (allItems) {
                final filtered = _langFilter == 'all'
                    ? allItems
                    : allItems.where((r) => r.language.toLowerCase() == _langFilter).toList();

                final bestWpm = allItems.isEmpty
                    ? 0.0
                    : allItems.map((e) => e.netWpm).reduce((a, b) => a > b ? a : b);
                final avgAcc = allItems.isEmpty
                    ? 0.0
                    : allItems.fold<double>(0, (s, e) => s + e.accuracy) / allItems.length;

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(typingResultsProvider),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      StudentHeroBanner(
                        badgeText: '${allItems.length} Tests Recorded',
                        title: 'Best Speed: ${bestWpm.toStringAsFixed(0)} WPM',
                        subtitle:
                            'Average Accuracy: ${avgAcc.toStringAsFixed(1)}%. Live keyboard typing tests run on Student Web Portal.',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _langFilter == 'all',
                            onSelected: (_) => setState(() => _langFilter = 'all'),
                          ),
                          ChoiceChip(
                            label: const Text('English'),
                            selected: _langFilter == 'english',
                            onSelected: (_) => setState(() => _langFilter = 'english'),
                          ),
                          ChoiceChip(
                            label: const Text('Hindi'),
                            selected: _langFilter == 'hindi',
                            onSelected: (_) => setState(() => _langFilter = 'hindi'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (filtered.isEmpty)
                        const EmptyView(
                          icon: Icons.keyboard_alt_outlined,
                          title: 'No typing reports yet',
                          subtitle:
                              'Complete an English or Hindi typing test on Student Web Portal to see full WPM & accuracy details here.',
                        )
                      else
                        ...filtered.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final r = entry.value;
                          final langColor =
                              r.language == 'hindi' ? AppColors.warning : AppColors.primary;
                          return FadeSlideIn(
                            index: idx,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _showResultDetailSheet(context, r),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          SoftPill(
                                            text: r.language.toUpperCase(),
                                            color: langColor,
                                          ),
                                          SoftPill(
                                            text: '${r.durationMinutes} min • ${r.netWpm.toStringAsFixed(0)} WPM',
                                            color: AppColors.success,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        r.paragraphTitle.isNotEmpty
                                            ? r.paragraphTitle
                                            : 'Typing Practice Test',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Gross: ${r.grossWpm.toStringAsFixed(0)} WPM',
                                              style: Theme.of(context).textTheme.bodySmall),
                                          Text('Accuracy: ${r.accuracy.toStringAsFixed(1)}%',
                                              style: const TextStyle(
                                                  color: AppColors.success,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12)),
                                          Text('Mistakes: ${r.totalMistakes}',
                                              style: const TextStyle(
                                                  color: AppColors.error,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            ),

            // Tab 2: Read-Only Practice Passages Reference
            parasAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(typingParagraphsProvider),
              ),
              data: (allPassages) {
                final filtered = _langFilter == 'all'
                    ? allPassages
                    : allPassages.where((p) => p.language.toLowerCase() == _langFilter).toList();
                if (filtered.isEmpty) {
                  return const EmptyView(
                    icon: Icons.article_outlined,
                    title: 'No typing passages available yet',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) {
                    final p = filtered[idx];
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
                                children: [
                                  SoftPill(
                                    text: p.language.toUpperCase(),
                                    color: p.language == 'hindi'
                                        ? AppColors.warning
                                        : AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  SoftPill(
                                    text: p.difficulty.toUpperCase(),
                                    color: AppColors.secondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                p.title,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                p.content,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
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
          ],
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DetailMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
