import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/misc_models.dart';
import '../../providers/app_providers.dart';

class VideoLecturesScreen extends ConsumerStatefulWidget {
  const VideoLecturesScreen({super.key});

  @override
  ConsumerState<VideoLecturesScreen> createState() => _VideoLecturesScreenState();
}

class _VideoLecturesScreenState extends ConsumerState<VideoLecturesScreen> {
  String? _selectedCourseId;
  String? _selectedCategoryId;

  Future<void> _openYoutubeVideo(VideoLectureModel video) async {
    final uri = Uri.tryParse(video.youtubeUrl);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open YouTube video')),
        );
      }
    }
  }

  Map<String, List<VideoLectureModel>> _groupByCategory(List<VideoLectureModel> videos) {
    final grouped = <String, List<VideoLectureModel>>{};
    for (final v in videos) {
      final key = v.categoryName.isNotEmpty ? v.categoryName : 'General';
      grouped.putIfAbsent(key, () => []).add(v);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(publicCoursesProvider);
    final catsAsync = ref.watch(categoriesProvider);
    final filter = (courseId: _selectedCourseId, categoryId: _selectedCategoryId);
    final videosAsync = ref.watch(videosProvider(filter));

    return Scaffold(
      appBar: AppBar(title: const Text('Video Classes')),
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
              height: 54,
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
            child: videosAsync.when(
              loading: () => const LoadingView(message: 'Loading video classes...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(videosProvider(filter)),
              ),
              data: (videos) {
                if (videos.isEmpty) {
                  return const EmptyView(
                    icon: Icons.play_circle_outline_rounded,
                    title: 'No video classes available yet',
                  );
                }

                final grouped = _groupByCategory(videos);
                final entries = grouped.entries.toList();

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(videosProvider(filter)),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: entries.length,
                    itemBuilder: (_, sectionIdx) {
                      final entry = entries[sectionIdx];
                      final categoryTitle = entry.key;
                      final items = entry.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    categoryTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${items.length} ${items.length == 1 ? 'Video' : 'Videos'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...items.asMap().entries.map((itemEntry) {
                            final idx = itemEntry.key;
                            final video = itemEntry.value;
                            final thumb = video.thumbnailUrl.isNotEmpty
                                ? video.thumbnailUrl
                                : 'https://img.youtube.com/vi/${video.youtubeId}/hqdefault.jpg';

                            return FadeSlideIn(
                              index: idx,
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _openYoutubeVideo(video),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      AspectRatio(
                                        aspectRatio: 16 / 9,
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Image.network(
                                              thumb,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Container(
                                                color: Colors.black87,
                                                child: const Icon(
                                                  Icons.play_circle_fill_rounded,
                                                  size: 52,
                                                  color: Colors.white54,
                                                ),
                                              ),
                                            ),
                                            Container(color: Colors.black26),
                                            const Center(
                                              child: CircleAvatar(
                                                radius: 26,
                                                backgroundColor: Color(0xFFE11D48),
                                                child: Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 32,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            if (video.durationLabel.isNotEmpty)
                                              Positioned(
                                                right: 10,
                                                bottom: 10,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black87,
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    video.durationLabel,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            if (video.courseLabel.isNotEmpty) ...[
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary.withValues(alpha: 0.12),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  video.courseLabel,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                            ],
                                            Text(
                                              video.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(fontWeight: FontWeight.bold),
                                            ),
                                            if (video.description.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                video.description,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context).textTheme.bodySmall,
                                              ),
                                            ],
                                            const SizedBox(height: 8),
                                            const Row(
                                              children: [
                                                Icon(
                                                  Icons.ondemand_video_rounded,
                                                  size: 16,
                                                  color: Color(0xFFE11D48),
                                                ),
                                                SizedBox(width: 6),
                                                Text(
                                                  'Tap to Watch on YouTube',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFFE11D48),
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
                              ),
                            );
                          }),
                        ],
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
