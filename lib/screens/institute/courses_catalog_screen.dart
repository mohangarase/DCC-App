import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../models/institute_models.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class CoursesCatalogScreen extends ConsumerWidget {
  final bool embedded;
  const CoursesCatalogScreen({super.key, this.embedded = false});

  void _showCourseSheet(BuildContext context, CourseModel course) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Row(
              children: [
                SoftPill(
                  text: course.shortName.isNotEmpty ? course.shortName : course.code,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                SoftPill(
                  text: '${course.availableSeats} Seats Open',
                  color: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              course.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SoftPill(text: 'Duration: ${course.durationLabel}', color: AppColors.secondary),
                SoftPill(text: 'Fee: ₹${course.totalFee.toStringAsFixed(0)}', color: AppColors.violet),
                if (course.eligibility.isNotEmpty)
                  SoftPill(text: 'Eligibility: ${course.eligibility}', color: AppColors.warning),
              ],
            ),
            const SizedBox(height: 12),
            Text(course.description),
            if (course.highlights.isNotEmpty) ...[
              const SizedBox(height: 14),
              ...course.highlights.map(
                (h) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(child: Text(h, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Syllabus & Modules',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...course.semesters.map(
              (sem) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sem.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      ...sem.subjects.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(s.name, style: const TextStyle(fontSize: 13))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(
                  context,
                  AppRoutes.onlineAdmission,
                  arguments: {'courseId': course.id},
                );
              },
              icon: const Icon(Icons.app_registration_rounded),
              label: const Text('Apply Online for This Course'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(publicCoursesProvider);
    final batchesAsync = ref.watch(publicBatchesProvider(null));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !embedded,
          title: const Text('Courses & Batches'),
          actions: [
            IconButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.publicHome),
              icon: const Icon(Icons.public_rounded),
              tooltip: 'Institute Website',
            ),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.onlineAdmission),
              icon: const Icon(Icons.app_registration_rounded, size: 17),
              label: const Text('Apply'),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Courses'),
              Tab(text: 'Open Batches'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Courses
            coursesAsync.when(
              loading: () => const LoadingView(message: 'Loading courses...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(publicCoursesProvider),
              ),
              data: (courses) {
                if (courses.isEmpty) {
                  return const EmptyView(icon: Icons.school_outlined, title: 'No courses available yet');
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(publicCoursesProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: courses.length,
                    itemBuilder: (_, idx) {
                      final c = courses[idx];
                      final colors = [AppColors.primary, AppColors.violet, AppColors.secondary];
                      final accent = colors[idx % colors.length];
                      return FadeSlideIn(
                        index: idx,
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [accent, accent.withValues(alpha: 0.75)],
                                  ),
                                  borderRadius:
                                      const BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      c.shortName.isNotEmpty ? c.shortName : c.code,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '₹${c.totalFee.toStringAsFixed(0)} • ${c.durationLabel}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.description,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        SoftPill(
                                          text: '${c.semesters.length} Modules',
                                          color: AppColors.primary,
                                        ),
                                        SoftPill(
                                          text: '${c.availableSeats} Seats Available',
                                          color: AppColors.success,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => _showCourseSheet(context, c),
                                            child: const Text('View Syllabus'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => Navigator.pushNamed(
                                              context,
                                              AppRoutes.onlineAdmission,
                                              arguments: {'courseId': c.id},
                                            ),
                                            child: const Text('Apply Now'),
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
                      );
                    },
                  ),
                );
              },
            ),

            // Tab 2: Available Batches
            batchesAsync.when(
              loading: () => const LoadingView(message: 'Loading batches...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(publicBatchesProvider(null)),
              ),
              data: (batches) {
                if (batches.isEmpty) {
                  return const EmptyView(icon: Icons.event_busy_outlined, title: 'No open batches available');
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(publicBatchesProvider(null)),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: batches.length,
                    itemBuilder: (_, idx) {
                      final b = batches[idx];
                      final pct = b.maxCapacity > 0
                          ? (b.enrolledCount / b.maxCapacity).clamp(0.0, 1.0)
                          : 0.0;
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
                                    Expanded(
                                      child: Text(
                                        b.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    SoftPill(
                                      text: '${b.availableSeats} Seats Free',
                                      color: b.availableSeats > 0
                                          ? AppColors.success
                                          : AppColors.error,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b.courseTitle,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${b.timing} (${b.daysOfWeek}) • ${b.roomName}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 7,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                                    color: b.availableSeats > 0
                                        ? AppColors.primary
                                        : AppColors.error,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${b.enrolledCount} / ${b.maxCapacity} seats filled',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: b.availableSeats > 0
                                        ? () => Navigator.pushNamed(
                                              context,
                                              AppRoutes.onlineAdmission,
                                              arguments: {'courseId': b.courseId, 'batchId': b.id},
                                            )
                                        : null,
                                    child: Text(b.availableSeats > 0 ? 'Join This Batch' : 'Batch Full'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
