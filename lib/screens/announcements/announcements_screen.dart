import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  Color _badgeColor(String type) {
    switch (type.toLowerCase()) {
      case 'urgent':
        return AppColors.error;
      case 'exam':
        return AppColors.primary;
      case 'quiz':
        return AppColors.success;
      default:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final annAsync = ref.watch(announcementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notices & Announcements')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(announcementsProvider.future),
        child: annAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(announcementsProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyView(icon: Icons.campaign_outlined, title: 'No announcements yet');
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, idx) {
                final a = items[idx];
                final c = _badgeColor(a.type);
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
                            children: [
                              SoftPill(text: a.type.toUpperCase(), color: c),
                              if (a.isPinned) ...[
                                const SizedBox(width: 8),
                                const SoftPill(text: 'PINNED', color: AppColors.warning),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            a.title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(a.message, style: const TextStyle(height: 1.4)),
                          const SizedBox(height: 10),
                          Text(
                            Formatters.dateTime(a.createdAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
