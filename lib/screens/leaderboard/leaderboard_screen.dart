import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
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
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (entries.length >= 3) ...[
                  StudentHeroBanner(
                    gradient: AppColors.warmGradient,
                    badgeText: 'Top Performers',
                    title: 'Center Champions',
                    subtitle: 'Rankings updated automatically from verified quiz attempts.',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: entries.take(3).map((e) {
                      final badgeColors = [AppColors.warning, AppColors.secondary, AppColors.accent];
                      final color = badgeColors[(e.rank - 1).clamp(0, 2)];
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: e.rank < 3 ? 8 : 0),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: color,
                                    foregroundColor: Colors.white,
                                    child: Text('#${e.rank}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900, fontSize: 12)),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    e.studentName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800, fontSize: 12.5),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${e.percentage.toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                ],
                ...entries.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  return FadeSlideIn(
                    index: idx,
                    child: Card(
                      color: item.isCurrentUser ? AppColors.primary.withValues(alpha: 0.08) : null,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.rank <= 3 ? AppColors.warning : AppColors.primary,
                          foregroundColor: Colors.white,
                          child: Text('#${item.rank}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                        title: Text(
                          item.isCurrentUser ? '${item.studentName} (You)' : item.studentName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        trailing: SoftPill(
                          text: '${item.percentage.toStringAsFixed(1)}%',
                          color: item.isCurrentUser ? AppColors.primary : AppColors.success,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
