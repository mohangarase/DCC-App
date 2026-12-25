import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class StudyMaterialsScreen extends ConsumerStatefulWidget {
  const StudyMaterialsScreen({super.key});

  @override
  ConsumerState<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends ConsumerState<StudyMaterialsScreen> {
  String? _selectedCourseId;
  String? _selectedCategoryId;

  Future<void> _openPdf(String fileUrl) async {
    final fullUrl = Uri.parse(AppConfig.resolveMediaUrl(fileUrl));
    if (!await launchUrl(fullUrl, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open PDF document')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(publicCoursesProvider);
    final catsAsync = ref.watch(categoriesProvider);
    final filter = (courseId: _selectedCourseId, categoryId: _selectedCategoryId);
    final matsAsync = ref.watch(materialsProvider(filter));

    return Scaffold(
      appBar: AppBar(title: const Text('Study Materials')),
      body: Column(
        children: [
          coursesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (courses) {
              if (courses.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Courses'),
                        selected: _selectedCourseId == null,
                        onSelected: (_) => setState(() => _selectedCourseId = null),
                      ),
                    ),
                    ...courses.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c.shortName.isNotEmpty ? c.shortName : c.title),
                          selected: _selectedCourseId == c.id,
                          onSelected: (_) => setState(() => _selectedCourseId = c.id),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          catsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (cats) => SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Categories'),
                      selected: _selectedCategoryId == null,
                      onSelected: (_) => setState(() => _selectedCategoryId = null),
                    ),
                  ),
                  ...cats.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _selectedCategoryId == c.id,
                        onSelected: (_) => setState(() => _selectedCategoryId = c.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: matsAsync.when(
              loading: () => const LoadingView(message: 'Loading PDFs...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(materialsProvider(filter)),
              ),
              data: (materials) {
                if (materials.isEmpty) {
                  return const EmptyView(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'No study materials yet',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: materials.length,
                  itemBuilder: (_, idx) {
                    final m = materials[idx];
                    final prefix = m.courseLabel.isNotEmpty
                        ? '${m.courseLabel} • ${m.categoryName}'
                        : m.categoryName;
                    return FadeSlideIn(
                      index: idx,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFEE2E2),
                            child: Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
                          ),
                          title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('$prefix • ${(m.fileSizeBytes / 1024).toStringAsFixed(0)} KB'),
                          trailing: IconButton(
                            icon: const Icon(Icons.download_rounded),
                            onPressed: () => _openPdf(m.fileUrl),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
