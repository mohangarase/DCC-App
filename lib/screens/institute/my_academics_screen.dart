import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class MyAcademicsScreen extends ConsumerWidget {
  const MyAcademicsScreen({super.key});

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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.school_outlined, size: 42, color: AppColors.primary),
                          const SizedBox(height: 8),
                          const Text(
                            'No active course enrollment yet',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                            child: const Text('Explore Courses & Apply'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...data.enrollments.map(
                    (en) => Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Roll No: ${en.rollNumber}',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              en.course?.title ?? 'Enrolled Course',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Batch: ${en.batch?.name ?? '-'} • ${en.batch?.timing ?? '-'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (en.course != null && en.course!.semesters.isNotEmpty) ...[
                              const Divider(height: 22),
                              const Text('Syllabus', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              ...en.course!.semesters.map(
                                (sem) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(sem.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600, fontSize: 13)),
                                      ...sem.subjects.map(
                                        (s) => Text('• ${s.name}',
                                            style: const TextStyle(fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                if (data.admissions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'My Admission Applications',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...data.admissions.map(
                    (a) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(a.courseTitle),
                        subtitle: Text('${a.admissionNumber} • ${a.batchName}'),
                        trailing: Chip(label: Text(a.status.toUpperCase())),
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
