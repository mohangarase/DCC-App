import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizCategoriesScreen extends ConsumerWidget {
  const QuizCategoriesScreen({super.key});

  Color _parseColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16) ?? 0xFF4F46E5;
    return Color(value);
  }

  IconData _subjectIcon(CategoryModel cat) {
    final key = '${cat.icon} ${cat.slug} ${cat.name}'.toLowerCase();
    if (key.contains('word') || key.contains('description')) return Icons.description_rounded;
    if (key.contains('excel') || key.contains('table')) return Icons.table_chart_rounded;
    if (key.contains('powerpoint') || key.contains('slideshow')) return Icons.slideshow_rounded;
    if (key.contains('internet') || key.contains('public')) return Icons.language_rounded;
    if (key.contains('program') || key.contains('code')) return Icons.code_rounded;
    if (key.contains('hardware') || key.contains('memory')) return Icons.memory_rounded;
    if (key.contains('general') || key.contains('gk')) return Icons.lightbulb_rounded;
    return Icons.computer_rounded;
  }

  String _subtitleText(CategoryModel cat) {
    if (cat.description.trim().isNotEmpty) return cat.description.trim();
    return 'Topic-wise MCQs & timed practice tests';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice & Quizzes'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.quizList),
            icon: const Icon(Icons.list_alt_rounded, size: 18),
            label: const Text('All Quizzes'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(categoriesProvider.future),
        child: catsAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) =>
              ErrorView(message: e.toString(), onRetry: () => ref.invalidate(categoriesProvider)),
          data: (categories) {
            if (categories.isEmpty) {
              return const EmptyView(icon: Icons.category_outlined, title: 'No categories available');
            }
            final totalQuizzes = categories.fold<int>(0, (sum, c) => sum + c.quizCount);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StudentHeroBanner(
                  badgeText: '${categories.length} Subjects • $totalQuizzes Quizzes',
                  title: 'Test Your Skills Topic by Topic',
                  subtitle: 'Pick a subject below or browse all timed MCQ mock exams.',
                  bottomAction: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF312E81),
                    ),
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.quizList),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Browse All Quizzes'),
                  ),
                ),
                const SizedBox(height: 18),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (_, idx) {
                    final cat = categories[idx];
                    final color = _parseColor(cat.colorHex);
                    final icon = _subjectIcon(cat);
                    final quizLabel = cat.quizCount == 1 ? '1 Quiz' : '${cat.quizCount} Quizzes';

                    return FadeSlideIn(
                      index: idx,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.quizList,
                            arguments: {'categoryId': cat.id, 'categoryName': cat.name},
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  color.withValues(alpha: isDark ? 0.20 : 0.10),
                                  isDark ? const Color(0xFF172033) : Colors.white,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: color.withValues(alpha: isDark ? 0.35 : 0.24),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.09),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -12,
                                  top: -10,
                                  child: Icon(
                                    icon,
                                    size: 74,
                                    color: color.withValues(alpha: 0.08),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [color, color.withValues(alpha: 0.78)],
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: color.withValues(alpha: 0.28),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Icon(icon, color: Colors.white, size: 20),
                                          ),
                                          SoftPill(text: quizLabel, color: color),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        cat.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Expanded(
                                        child: Text(
                                          _subtitleText(cat),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                fontSize: 11.5,
                                                height: 1.3,
                                              ),
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            cat.quizCount > 0 ? 'Start Practice' : 'Explore Subject',
                                            style: TextStyle(
                                              color: color,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: 0.14),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 14,
                                              color: color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
