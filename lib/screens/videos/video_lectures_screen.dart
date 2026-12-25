import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../models/misc_models.dart';
import '../../providers/app_providers.dart';

class VideoLecturesScreen extends ConsumerStatefulWidget {
  const VideoLecturesScreen({super.key});

  @override
  ConsumerState<VideoLecturesScreen> createState() => _VideoLecturesScreenState();
}

class _VideoLecturesScreenState extends ConsumerState<VideoLecturesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String? _selectedCourseId;
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openInAppPlayer(VideoLectureModel video, List<VideoLectureModel> allVideos) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _InAppVideoPlayerScreen(
          initialVideo: video,
          playlist: allVideos,
        ),
      ),
    );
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
    final qText = _searchCtrl.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Video Classes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: SearchFilterField(
              controller: _searchCtrl,
              hintText: 'Search video classes, courses, topics...',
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
            child: videosAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(videosProvider(filter)),
              ),
              data: (allVideos) {
                final videos = qText.isEmpty
                    ? allVideos
                    : allVideos
                        .where((v) =>
                            v.title.toLowerCase().contains(qText) ||
                            v.description.toLowerCase().contains(qText) ||
                            v.categoryName.toLowerCase().contains(qText) ||
                            v.courseLabel.toLowerCase().contains(qText))
                        .toList();

                if (videos.isEmpty) {
                  return const EmptyView(
                    icon: Icons.play_circle_outline_rounded,
                    title: 'No video classes found',
                    subtitle: 'Try another course, category, or search term.',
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
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                SoftPill(
                                  text: '${items.length} ${items.length == 1 ? 'Video' : 'Videos'}',
                                  color: AppColors.primary,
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
                                margin: const EdgeInsets.only(bottom: 14),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _openInAppPlayer(video, videos),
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
                                            Center(
                                              child: Container(
                                                padding: const EdgeInsets.all(14),
                                                decoration: BoxDecoration(
                                                  gradient: AppColors.warmGradient,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withValues(alpha: 0.3),
                                                      blurRadius: 12,
                                                    ),
                                                  ],
                                                ),
                                                child: const Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 30,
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
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black87,
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    video.durationLabel,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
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
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                if (video.courseLabel.isNotEmpty)
                                                  SoftPill(
                                                    text: video.courseLabel,
                                                    color: AppColors.violet,
                                                  ),
                                                if (video.categoryName.isNotEmpty)
                                                  SoftPill(
                                                    text: video.categoryName,
                                                    color: AppColors.primary,
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              video.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(fontWeight: FontWeight.w800),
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
                                            const SizedBox(height: 10),
                                            const Row(
                                              children: [
                                                Icon(
                                                  Icons.play_circle_filled_rounded,
                                                  size: 16,
                                                  color: AppColors.primary,
                                                ),
                                                SizedBox(width: 6),
                                                Text(
                                                  'Watch Inside App',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.primary,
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

class _InAppVideoPlayerScreen extends StatefulWidget {
  final VideoLectureModel initialVideo;
  final List<VideoLectureModel> playlist;

  const _InAppVideoPlayerScreen({
    required this.initialVideo,
    required this.playlist,
  });

  @override
  State<_InAppVideoPlayerScreen> createState() => _InAppVideoPlayerScreenState();
}

class _InAppVideoPlayerScreenState extends State<_InAppVideoPlayerScreen> {
  late VideoLectureModel _currentVideo;
  late final WebViewController _controller;
  bool _loadingPlayer = true;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.initialVideo;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loadingPlayer = false);
          },
        ),
      );
    _loadVideo(_currentVideo);
  }

  void _loadVideo(VideoLectureModel video) {
    setState(() {
      _currentVideo = video;
      _loadingPlayer = true;
    });
    final vid = video.youtubeId;
    final html = '''
<!DOCTYPE html>
<html>
  <head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
    <style>
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
      iframe { width: 100%; height: 100%; border: 0; }
    </style>
  </head>
  <body>
    <iframe
      src="https://www.youtube.com/embed/$vid?autoplay=1&rel=0&playsinline=1&modestbranding=1"
      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; fullscreen"
      allowfullscreen>
    </iframe>
  </body>
</html>
''';
    _controller.loadHtmlString(html, baseUrl: 'https://www.youtube.com');
  }

  Future<void> _openExternalFallback() async {
    final uri = Uri.tryParse(_currentVideo.youtubeUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final upNext = widget.playlist.where((v) => v.id != _currentVideo.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentVideo.categoryName.isNotEmpty ? _currentVideo.categoryName : 'Video Player',
        ),
        actions: [
          IconButton(
            tooltip: 'Open in YouTube App',
            onPressed: _openExternalFallback,
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_loadingPlayer)
                  Container(
                    color: Colors.black,
                    child: const Center(
                      child: GradientLoader(size: 46, strokeWidth: 4.5),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (_currentVideo.courseLabel.isNotEmpty)
                      SoftPill(text: _currentVideo.courseLabel, color: AppColors.violet),
                    if (_currentVideo.categoryName.isNotEmpty)
                      SoftPill(text: _currentVideo.categoryName, color: AppColors.primary),
                    if (_currentVideo.durationLabel.isNotEmpty)
                      SoftPill(text: _currentVideo.durationLabel, color: AppColors.secondary),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _currentVideo.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (_currentVideo.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _currentVideo.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (upNext.isNotEmpty) ...[
                  const Divider(height: 28),
                  const SectionHeader(title: 'Up Next Classes'),
                  const SizedBox(height: 10),
                  ...upNext.map((v) {
                    final thumb = v.thumbnailUrl.isNotEmpty
                        ? v.thumbnailUrl
                        : 'https://img.youtube.com/vi/${v.youtubeId}/hqdefault.jpg';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            thumb,
                            width: 84,
                            height: 54,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 84,
                              height: 54,
                              color: Colors.black87,
                              child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                            ),
                          ),
                        ),
                        title: Text(
                          v.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        subtitle: Text(
                          [
                            if (v.courseLabel.isNotEmpty) v.courseLabel,
                            if (v.categoryName.isNotEmpty) v.categoryName,
                          ].join(' • '),
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        onTap: () => _loadVideo(v),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
