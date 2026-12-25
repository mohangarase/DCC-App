import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/institute_models.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class CoursesCatalogScreen extends ConsumerWidget {
  const CoursesCatalogScreen({super.key});

  void _showCourseSheet(BuildContext context, CourseModel course) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              course.shortName.isNotEmpty ? course.shortName : course.code,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              course.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('Duration: ${course.durationLabel}')),
                Chip(label: Text('Fee: ₹${course.totalFee.toStringAsFixed(0)}')),
                Chip(label: Text('${course.availableSeats} Seats Open')),
              ],
            ),
            const SizedBox(height: 12),
            Text(course.description),
            const SizedBox(height: 16),
            Text(
              'Syllabus & Modules',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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
                      Text(sem.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ...sem.subjects.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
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
                Navigator.pushNamed(context, AppRoutes.onlineAdmission, arguments: {'courseId': course.id});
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
          title: const Text('Courses & Batches'),
          actions: [
            IconButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.about),
              icon: const Icon(Icons.info_outline_rounded),
              tooltip: 'About Institute',
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.onlineAdmission),
              child: const Text('Apply'),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Courses'),
              Tab(text: 'Available Batches'),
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        c.shortName.isNotEmpty ? c.shortName : c.code,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₹${c.totalFee.toStringAsFixed(0)} • ${c.durationLabel}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  c.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(c.description, maxLines: 3, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _showCourseSheet(context, c),
                                        child: const Text('Syllabus'),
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
                      return Card(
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
                                          ?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Chip(
                                    label: Text('${b.availableSeats} Seats Free'),
                                  ),
                                ],
                              ),
                              Text(b.courseTitle, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Text('${b.timing} (${b.daysOfWeek}) • ${b.roomName}'),
                              const SizedBox(height: 10),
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
