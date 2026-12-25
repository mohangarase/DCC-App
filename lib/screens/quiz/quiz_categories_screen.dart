import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizCategoriesScreen extends ConsumerWidget {
  const QuizCategoriesScreen({super.key});

  Color _parseColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16) ?? 0xFF4F46E5;
    return Color(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);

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
          loading: () => const LoadingView(message: 'Loading quiz subjects...'),
          error: (e, _) =>
              ErrorView(message: e.toString(), onRetry: () => ref.invalidate(categoriesProvider)),
          data: (categories) {
            if (categories.isEmpty) {
              return const EmptyView(icon: Icons.category_outlined, title: 'No categories available');
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StudentHeroBanner(
                  badgeText: '${categories.length} Subjects Ready',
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
                    childAspectRatio: 1.02,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (_, idx) {
                    final cat = categories[idx];
                    final color = _parseColor(cat.colorHex);
                    return FadeSlideIn(
                      index: idx,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.quizList,
                          arguments: {'categoryId': cat.id, 'categoryName': cat.name},
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [color, color.withValues(alpha: 0.72)],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.computer_rounded, color: Colors.white, size: 22),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cat.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800, fontSize: 14.5),
                                    ),
                                    const SizedBox(height: 6),
                                    SoftPill(
                                      text: '${cat.quizCount} Quizzes',
                                      color: color,
                                    ),
                                  ],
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
