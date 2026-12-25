import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final dashAsync = ref.watch(dashboardProvider);
    final acadAsync = ref.watch(myAcademicsProvider);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.publicHome),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dhakshita Computer Center',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Hi, ${user?.fullName ?? "Student"} • Tap for Website',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Video Classes',
            icon: const Icon(Icons.play_circle_outline_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.videos),
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(myAcademicsProvider);
          return ref.refresh(dashboardProvider.future);
        },
        child: dashAsync.when(
          loading: () => const LoadingView(message: 'Loading your learning portal...'),
          error: (err, _) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Modern EdTech Hero Banner with Circular Average Progress Ring
              FadeSlideIn(
                index: 0,
                child: StudentHeroBanner(
                  badgeText: 'Student Learning Portal',
                  title: 'Learn Smarter.\nPractice Faster.',
                  subtitle:
                      'Attempt timed MCQ quizzes, practice Hindi & English typing, join live classes, and watch lectures.',
                  trailing: ScoreProgressRing(percentage: data.averageScore),
                  bottomAction: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.quizList),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Explore Quizzes'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.typing),
                        icon: const Icon(Icons.keyboard_rounded, size: 17),
                        label: const Text('Typing Lab'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Active Enrollment / Admission Status Banner (Synced with Web Dashboard)
              FadeSlideIn(
                index: 1,
                child: acadAsync.maybeWhen(
                  data: (acad) {
                    if (acad.enrollments.isNotEmpty) {
                      final en = acad.enrollments.first;
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.myAcademics),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.emeraldGradient,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.badge_rounded, color: Colors.white),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SoftPill(
                                        text: 'Roll No: ${en.rollNumber}',
                                        color: AppColors.success,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        en.course?.title ?? 'Enrolled Course',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        '${en.batch?.name ?? "Batch"} • ${en.batch?.timing ?? ""}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.school_rounded, color: AppColors.primary),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Enroll in MP CPCT, DCA or PGDCA',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                    ),
                                    Text(
                                      acad.admissions.isNotEmpty
                                          ? 'Latest Application: ${acad.admissions.first.admissionNumber} (${acad.admissions.first.status.toUpperCase()})'
                                          : 'Explore career programs, check open seats & apply online.',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 14),

              // Compact Colorful KPI Row
              FadeSlideIn(
                index: 2,
                child: Row(
                  children: [
                    Expanded(
                      child: _MetricChipCard(
                        title: 'Quizzes',
                        value: '${data.totalQuizzes}',
                        icon: Icons.library_books_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricChipCard(
                        title: 'Completed',
                        value: '${data.completedQuizzes}',
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricChipCard(
                        title: 'Best',
                        value: '${data.bestScore.toStringAsFixed(0)}%',
                        icon: Icons.emoji_events_rounded,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Modern Student Learning Hub Grid (Not flat admin rows!)
              const SectionHeader(title: 'Learning Hub & Features'),
              const SizedBox(height: 10),
              FadeSlideIn(
                index: 3,
                child: GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.0,
                  children: [
                    _HubTile(
                      icon: Icons.videocam_rounded,
                      label: 'Live Class',
                      color: AppColors.error,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.liveClassroom),
                    ),
                    _HubTile(
                      icon: Icons.keyboard_rounded,
                      label: 'Typing Lab',
                      color: AppColors.secondary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.typing),
                    ),
                    _HubTile(
                      icon: Icons.play_circle_fill_rounded,
                      label: 'Video Classes',
                      color: AppColors.accent,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.videos),
                    ),
                    _HubTile(
                      icon: Icons.picture_as_pdf_rounded,
                      label: 'PDF Notes',
                      color: Colors.deepOrange,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.studyMaterials),
                    ),
                    _HubTile(
                      icon: Icons.badge_rounded,
                      label: 'My Course',
                      color: AppColors.success,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.myAcademics),
                    ),
                    _HubTile(
                      icon: Icons.app_registration_rounded,
                      label: 'Admission',
                      color: AppColors.violet,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.onlineAdmission),
                    ),
                    _HubTile(
                      icon: Icons.emoji_events_rounded,
                      label: 'Leaderboard',
                      color: AppColors.warning,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.leaderboard),
                    ),
                    _HubTile(
                      icon: Icons.campaign_rounded,
                      label: 'Notices',
                      color: Colors.teal,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.announcements),
                    ),
                    _HubTile(
                      icon: Icons.public_rounded,
                      label: 'Website',
                      color: AppColors.primary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.publicHome),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Available Quizzes
              SectionHeader(
                title: 'Featured Quizzes',
                actionLabel: 'See All →',
                onAction: () => Navigator.pushNamed(context, AppRoutes.quizList),
              ),
              const SizedBox(height: 8),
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
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.quiz_rounded, color: AppColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SoftPill(
                                      text: q.categoryName.isEmpty ? 'Quiz' : q.categoryName,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      q.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 14.5),
                                    ),
                                    Text(
                                      '${q.totalQuestions} Qs • ${q.durationMinutes} min',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.quizInstructions,
                                  arguments: q.id,
                                ),
                                child: const Text('Start'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

              if (data.recentAnnouncements.isNotEmpty) ...[
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Latest Notices',
                  actionLabel: 'All Notices →',
                  onAction: () => Navigator.pushNamed(context, AppRoutes.announcements),
                ),
                const SizedBox(height: 8),
                ...data.recentAnnouncements.take(2).map(
                      (a) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.warning.withValues(alpha: 0.14),
                            child: const Icon(Icons.campaign_rounded, color: AppColors.warning),
                          ),
                          title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            a.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
              ],

              const SizedBox(height: 18),
              SectionHeader(
                title: 'Recent Quiz Results',
                actionLabel: 'History →',
                onAction: () => Navigator.pushNamed(context, AppRoutes.resultHistory),
              ),
              const SizedBox(height: 8),
              if (data.recentResults.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Complete a quiz to view your recent performance.'),
                  ),
                )
              else
                ...data.recentResults.take(3).map(
                      (r) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.detailedResult,
                            arguments: r.id,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: (r.isPassed ? AppColors.success : AppColors.error)
                                .withValues(alpha: 0.14),
                            child: Icon(
                              r.isPassed ? Icons.check_rounded : Icons.close_rounded,
                              color: r.isPassed ? AppColors.success : AppColors.error,
                            ),
                          ),
                          title: Text(r.quizTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(Formatters.dateTime(r.submittedAt)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${r.percentage.toStringAsFixed(0)}%',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              SoftPill(
                                text: r.isPassed ? 'PASS' : 'FAIL',
                                color: r.isPassed ? AppColors.success : AppColors.error,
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

class _MetricChipCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricChipCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HubTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.72)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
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
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
