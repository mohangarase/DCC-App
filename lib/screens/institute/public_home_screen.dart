import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/animated_widgets.dart';
import '../../core/widgets/modern_ui.dart';
import '../../core/widgets/state_views.dart';
import '../../models/misc_models.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class PublicHomeScreen extends ConsumerWidget {
  const PublicHomeScreen({super.key});

  Future<void> _launch(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open application')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(publicCoursesProvider);
    final batchesAsync = ref.watch(publicBatchesProvider(null));
    final settings = ref.watch(settingsProvider).valueOrNull ??
        const CenterSettingsModel(
          centerName: AppConfig.fullName,
          address: 'Main Education Campus, Computer Training Wing',
          timings: 'Mon – Sat: 8:00 AM – 7:00 PM',
          callNumber: AppConfig.supportPhone,
          whatsappNumber: AppConfig.supportWhatsApp,
        );
    final isLoggedIn = ref.watch(authProvider).status == AuthStatus.authenticated;
    final waDigits = settings.whatsappNumber.replaceAll(RegExp(r'\D'), '');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              settings.centerName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const Text(
              'MP CPCT • DCA • PGDCA Institute',
              style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          if (!isLoggedIn)
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          else
            TextButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.mainShell, (_) => false),
              child: const Text('Portal', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(publicCoursesProvider);
          ref.invalidate(publicBatchesProvider(null));
          ref.invalidate(settingsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            FadeSlideIn(
              index: 0,
              child: StudentHeroBanner(
                badgeText: 'Admissions Open • ${settings.timings}',
                title: 'Build Your Computer Career with Confidence',
                subtitle:
                    'Practical training for MP CPCT (Hindi/English Typing), DCA, and PGDCA with live classes & mock tests.',
                bottomAction: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryDark,
                      ),
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.onlineAdmission),
                      icon: const Icon(Icons.app_registration_rounded, size: 18),
                      label: const Text('Apply Online'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.onlineAdmission,
                        arguments: {'initialTab': 1},
                      ),
                      icon: const Icon(Icons.track_changes_rounded, size: 18),
                      label: const Text('Track Status'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Quick Actions Row
            FadeSlideIn(
              index: 1,
              child: Row(
                children: [
                  Expanded(
                    child: _ShowcaseActionTile(
                      icon: Icons.school_rounded,
                      label: 'Courses',
                      color: AppColors.primary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShowcaseActionTile(
                      icon: Icons.info_outline_rounded,
                      label: 'About Us',
                      color: AppColors.violet,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.about),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShowcaseActionTile(
                      icon: Icons.call_rounded,
                      label: 'Call',
                      color: AppColors.success,
                      onTap: () => _launch(context, Uri.parse('tel:${settings.callNumber}')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShowcaseActionTile(
                      icon: Icons.chat_rounded,
                      label: 'WhatsApp',
                      color: const Color(0xFF16A34A),
                      onTap: () => _launch(context, Uri.parse('https://wa.me/$waDigits')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            SectionHeader(
              title: 'Featured Career Programs',
              actionLabel: 'View All →',
              onAction: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
            ),
            const SizedBox(height: 10),
            coursesAsync.when(
              loading: () => const LoadingView(message: 'Loading courses...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(publicCoursesProvider),
              ),
              data: (courses) {
                if (courses.isEmpty) {
                  return const EmptyView(icon: Icons.school_outlined, title: 'No courses published yet');
                }
                return Column(
                  children: courses.map((c) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SoftPill(
                                  text: c.shortName.isNotEmpty ? c.shortName : c.code,
                                  color: AppColors.primary,
                                ),
                                SoftPill(
                                  text: '₹${c.totalFee.toStringAsFixed(0)} • ${c.durationLabel}',
                                  color: AppColors.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              c.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            if (c.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                c.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pushNamed(context, AppRoutes.coursesCatalog),
                                    child: const Text('Syllabus'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.onlineAdmission,
                                      arguments: {'courseId': c.id},
                                    ),
                                    child: const Text('Enroll Now'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 18),

            const SectionHeader(title: 'Upcoming & Open Batches'),
            const SizedBox(height: 10),
            batchesAsync.when(
              loading: () => const LoadingView(message: 'Loading open batches...'),
              error: (_, _) => const SizedBox.shrink(),
              data: (batches) {
                if (batches.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No batches announced right now.'),
                    ),
                  );
                }
                return Column(
                  children: batches.take(4).map((b) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 18),
                        ),
                        title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${b.courseTitle} • ${b.timing}'),
                        trailing: SoftPill(
                          text: '${b.availableSeats} free',
                          color: b.availableSeats > 0 ? AppColors.success : AppColors.error,
                        ),
                        onTap: b.availableSeats > 0
                            ? () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.onlineAdmission,
                                  arguments: {'courseId': b.courseId, 'batchId': b.id},
                                )
                            : null,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ShowcaseActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShowcaseActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
