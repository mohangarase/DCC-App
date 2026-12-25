import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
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
              'Dhakshita Computer Center',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Welcome, ${user?.fullName ?? "Student"}',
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
              // Modern Gradient Hero Banner
              FadeSlideIn(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF0284C7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Learn Smarter. Practice Faster.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Attempt mock quizzes, review answers, and climb the DCC leaderboard.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.quizList),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Explore Quizzes'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // KPI Grid
              FadeSlideIn(
                index: 1,
                child: GridView.count(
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
              ),
              const SizedBox(height: 20),

              // Quick Access
              Text('Quick Access', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              FadeSlideIn(
                index: 2,
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.menu_book_rounded,
                        label: 'Study Notes',
                        color: AppColors.primary,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.studyMaterials),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.leaderboard_rounded,
                        label: 'Leaderboard',
                        color: AppColors.warning,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.leaderboard),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickTile(
                        icon: Icons.campaign_rounded,
                        label: 'Notices',
                        color: AppColors.secondary,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.announcements),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 3,
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE11D48).withValues(alpha: 0.12),
                      child: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFFE11D48)),
                    ),
                    title: const Text(
                      'Video Classes (YouTube)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('Watch subject & category-wise recorded tutorials'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.videos),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                index: 4,
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.school_rounded, color: AppColors.primary),
                          title: const Text('Courses & Admission',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.badge_rounded, color: AppColors.success),
                          title: const Text('My Course & Batch',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.myAcademics),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                index: 5,
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.videocam_rounded, color: AppColors.error),
                          title: const Text('Live Classroom',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.liveClassroom),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.keyboard_rounded, color: AppColors.secondary),
                          title: const Text('Typing Lab',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.typing),
                        ),
                      ),
                    ),
                  ],
                ),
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
                ...data.availableQuizzes.take(4).toList().asMap().entries.map(
                      (entry) => FadeSlideIn(
                        index: entry.key + 3,
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(entry.value.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${entry.value.categoryName} • ${entry.value.totalQuestions} Qs • ${entry.value.durationMinutes} min'),
                            trailing: FilledButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.quizInstructions,
                                arguments: entry.value.id,
                              ),
                              child: const Text('Start'),
                            ),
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
                ...data.recentResults.asMap().entries.map(
                      (entry) {
                        final r = entry.value;
                        return FadeSlideIn(
                          index: entry.key + 4,
                          child: Card(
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
                        );
                      },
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
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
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
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
