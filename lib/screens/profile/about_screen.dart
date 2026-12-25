import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/dcc_logo.dart';
import '../../models/misc_models.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.valueOrNull ??
        const CenterSettingsModel(
          centerName: AppConfig.fullName,
          address: 'Main Education Campus, Computer Training Wing',
          timings: 'Monday – Saturday: 8:00 AM – 7:00 PM',
          callNumber: AppConfig.supportPhone,
          whatsappNumber: AppConfig.supportWhatsApp,
          aboutText:
              'Dhakshita Computer Center (DCC) is dedicated to empowering students with practical computer education, MS Office mastery, programming fundamentals, English & Hindi typing skills, live classes, and interactive online mock tests.',
          directorName: 'DCC Faculty & Administration',
          establishedYear: '2020',
        );

    final features = const [
      (Icons.quiz_outlined, 'Online MCQ Quizzes', 'Topic-wise timed mock tests & instant results'),
      (Icons.ondemand_video_outlined, 'Video Classes', 'Category-wise practical YouTube lessons'),
      (Icons.menu_book_outlined, 'PDF Study Notes', 'Downloadable chapter-wise study guides'),
      (Icons.leaderboard_outlined, 'Leaderboard', 'Compare quiz scores and center rankings'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const DccLogo(size: 64),
                  const SizedBox(height: 12),
                  Text(
                    settings.centerName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Est. ${settings.establishedYear.isNotEmpty ? settings.establishedYear : '2020'} • ${settings.directorName.isNotEmpty ? settings.directorName : 'DCC Faculty'}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    settings.aboutText.isNotEmpty
                        ? settings.aboutText
                        : 'Dhakshita Computer Center (DCC) empowers students with practical computer education and online practice tests.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Key Learning Features',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...features.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Icon(item.$1, color: AppColors.primary),
                ),
                title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(item.$3),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Campus & Timings',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (settings.address.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(settings.address)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.access_time_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(settings.timings)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.helpSupport),
            icon: const Icon(Icons.support_agent_rounded),
            label: const Text('Contact & Help Support'),
          ),
        ],
      ),
    );
  }
}
