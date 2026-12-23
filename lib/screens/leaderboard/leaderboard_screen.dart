import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/app_providers.dart';

class LeaderboardScreen extends ConsumerWidget {
  final String? quizId;
  const LeaderboardScreen({super.key, this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lbAsync = ref.watch(leaderboardProvider(quizId));

    return Scaffold(
      appBar: AppBar(title: Text(quizId == null ? 'Student Leaderboard' : 'Quiz Leaderboard')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(leaderboardProvider(quizId).future),
        child: lbAsync.when(
          loading: () => const LoadingView(message: 'Loading rankings...'),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(leaderboardProvider(quizId)),
          ),
          data: (entries) {
            if (entries.isEmpty) {
              return const EmptyView(icon: Icons.emoji_events_outlined, title: 'No rankings available yet');
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (_, idx) {
                final item = entries[idx];
                return FadeSlideIn(
                  index: idx,
                  child: Card(
                    color: item.isCurrentUser ? AppColors.primary.withValues(alpha: 0.08) : null,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: item.rank <= 3 ? AppColors.warning : AppColors.primary,
                        foregroundColor: Colors.white,
                        child: Text('#${item.rank}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(
                        item.isCurrentUser ? '${item.studentName} (You)' : item.studentName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        '${item.percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
