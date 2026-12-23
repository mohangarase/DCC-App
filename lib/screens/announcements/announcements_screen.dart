import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final annAsync = ref.watch(announcementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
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
                              Chip(
                                label: Text(a.type.toUpperCase()),
                                visualDensity: VisualDensity.compact,
                              ),
                              if (a.isPinned) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.push_pin_rounded, size: 16, color: Colors.amber),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(a.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(a.message),
                          const SizedBox(height: 8),
                          Text(Formatters.dateTime(a.createdAt), style: Theme.of(context).textTheme.bodySmall),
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
