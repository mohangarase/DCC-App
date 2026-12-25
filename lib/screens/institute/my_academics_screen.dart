import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class MyAcademicsScreen extends ConsumerWidget {
  const MyAcademicsScreen({super.key});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acadAsync = ref.watch(myAcademicsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Course & Batch')),
      body: acadAsync.when(
        loading: () => const LoadingView(message: 'Loading course & batch...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(myAcademicsProvider),
        ),
        data: (data) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myAcademicsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (data.enrollments.isEmpty)
                  StudentHeroBanner(
                    badgeText: 'No Active Course Yet',
                    title: 'Join MP CPCT, DCA or PGDCA',
                    subtitle:
                        'Explore course syllabus, check open batch timings, and apply online directly from your app.',
                    bottomAction: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryDark,
                      ),
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                      icon: const Icon(Icons.school_rounded),
                      label: const Text('Explore Courses & Apply'),
                    ),
                  )
                else
                  ...data.enrollments.asMap().entries.map(
                    (entry) {
                      final en = entry.value;
                      return FadeSlideIn(
                        index: entry.key,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StudentHeroBanner(
                              gradient: AppColors.emeraldGradient,
                              badgeText: 'Roll No: ${en.rollNumber}',
                              title: en.course?.title ?? 'Enrolled Course',
                              subtitle:
                                  'Batch: ${en.batch?.name ?? '-'} • ${en.batch?.timing ?? '-'} (${en.batch?.daysOfWeek ?? 'Mon - Sat'})',
                            ),
                            if (en.course != null && en.course!.semesters.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const SectionHeader(title: 'Course Syllabus & Modules'),
                              const SizedBox(height: 8),
                              ...en.course!.semesters.map(
                                (sem) => Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SoftPill(text: sem.title, color: AppColors.primary),
                                        const SizedBox(height: 10),
                                        ...sem.subjects.map(
                                          (s) => Padding(
                                            padding: const EdgeInsets.only(bottom: 6),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded,
                                                    size: 16, color: AppColors.success),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(s.name,
                                                      style: const TextStyle(fontSize: 13.5)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                if (data.admissions.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const SectionHeader(title: 'My Admission Applications'),
                  const SizedBox(height: 8),
                  ...data.admissions.map(
                    (a) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _statusColor(a.status).withValues(alpha: 0.14),
                          child: Icon(Icons.assignment_turned_in_rounded,
                              color: _statusColor(a.status)),
                        ),
                        title: Text(a.courseTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${a.admissionNumber} • ${a.batchName}'),
                        trailing: SoftPill(
                          text: a.status.toUpperCase(),
                          color: _statusColor(a.status),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
