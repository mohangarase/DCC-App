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
    final catsAsync = ref.watch(categoriesProvider);
    final matsAsync = ref.watch(materialsProvider(_selectedCategoryId));

    return Scaffold(
      appBar: AppBar(title: const Text('Study Materials')),
      body: Column(
        children: [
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
                      label: const Text('All'),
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
                onRetry: () => ref.invalidate(materialsProvider(_selectedCategoryId)),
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
                          subtitle: Text('${m.categoryName} • ${(m.fileSizeBytes / 1024).toStringAsFixed(0)} KB'),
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
