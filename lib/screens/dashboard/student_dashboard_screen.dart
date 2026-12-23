import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final dashAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.fullName ?? "Student"}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              'Dakshita Computer Center',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(dashboardProvider.future),
        child: dashAsync.when(
          loading: () => const LoadingView(message: 'Loading dashboard...'),
          error: (err, _) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // KPI Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _KpiCard(
                    title: 'Total Quizzes',
                    value: '${data.totalQuizzes}',
                    icon: Icons.library_books_rounded,
                    color: AppColors.primary,
                  ),
                  _KpiCard(
                    title: 'Completed',
                    value: '${data.completedQuizzes}',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  _KpiCard(
                    title: 'Average Score',
                    value: '${data.averageScore.toStringAsFixed(1)}%',
                    icon: Icons.trending_up_rounded,
                    color: AppColors.secondary,
                  ),
                  _KpiCard(
                    title: 'Best Score',
                    value: '${data.bestScore.toStringAsFixed(1)}%',
                    icon: Icons.emoji_events_rounded,
                    color: AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Access
              Text('Quick Access', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.menu_book_rounded,
                      label: 'Study Notes',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.studyMaterials),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.leaderboard_rounded,
                      label: 'Leaderboard',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.leaderboard),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.campaign_rounded,
                      label: 'Notices',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.announcements),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Available Quizzes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Available Quizzes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.quizList),
                    child: const Text('See All'),
                  ),
                ],
              ),
              if (data.availableQuizzes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No published quizzes available right now.'),
                  ),
                )
              else
                ...data.availableQuizzes.take(4).map(
                      (q) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(q.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${q.categoryName} • ${q.totalQuestions} Qs • ${q.durationMinutes} min'),
                          trailing: FilledButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.quizInstructions,
                              arguments: q.id,
                            ),
                            child: const Text('Start'),
                          ),
                        ),
                      ),
                    ),

              const SizedBox(height: 18),
              Text('Recent Results', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (data.recentResults.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Complete a quiz to view your recent performance.'),
                  ),
                )
              else
                ...data.recentResults.map(
                      (r) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.detailedResult,
                            arguments: r.id,
                          ),
                          title: Text(r.quizTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(Formatters.dateTime(r.submittedAt)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${r.percentage.toStringAsFixed(1)}%',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
