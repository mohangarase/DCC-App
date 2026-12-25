import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class StudyMaterialsScreen extends ConsumerStatefulWidget {
  const StudyMaterialsScreen({super.key});

  @override
  ConsumerState<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends ConsumerState<StudyMaterialsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String? _selectedCourseId;
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
    final qText = _searchCtrl.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Study Library (PDFs)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: SearchFilterField(
              controller: _searchCtrl,
              hintText: 'Search study PDFs by title or topic...',
              onChanged: (_) => setState(() {}),
            ),
          ),
          coursesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (courses) {
              if (courses.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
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
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
              data: (allMaterials) {
                final materials = qText.isEmpty
                    ? allMaterials
                    : allMaterials
                        .where((m) =>
                            m.title.toLowerCase().contains(qText) ||
                            m.description.toLowerCase().contains(qText) ||
                            m.categoryName.toLowerCase().contains(qText) ||
                            m.courseLabel.toLowerCase().contains(qText))
                        .toList();

                if (materials.isEmpty) {
                  return const EmptyView(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'No study materials found',
                    subtitle: 'Try another course, category, or search term.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(materialsProvider(filter)),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: materials.length,
                    itemBuilder: (_, idx) {
                      final m = materials[idx];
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(Icons.picture_as_pdf_rounded,
                                          color: Colors.red, size: 24),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: [
                                              if (m.courseLabel.isNotEmpty)
                                                SoftPill(
                                                  text: m.courseLabel,
                                                  color: AppColors.violet,
                                                ),
                                              if (m.categoryName.isNotEmpty)
                                                SoftPill(
                                                  text: m.categoryName,
                                                  color: AppColors.primary,
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            m.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (m.description.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(m.description, style: Theme.of(context).textTheme.bodySmall),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${(m.fileSizeBytes / 1024).toStringAsFixed(0)} KB PDF',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                      ),
                                      onPressed: () => _openPdf(m.fileUrl),
                                      icon: const Icon(Icons.download_rounded, size: 18),
                                      label: const Text('View / Download'),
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
          ),
        ],
      ),
    );
  }
}
