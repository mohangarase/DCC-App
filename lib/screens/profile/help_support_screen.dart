import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/modern_ui.dart';
import '../../models/misc_models.dart';
import '../../providers/app_providers.dart';

class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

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
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.valueOrNull ??
        const CenterSettingsModel(
          centerName: AppConfig.fullName,
          address: 'Main Education Campus, Computer Training Wing',
          timings: 'Mon - Sat: 8:00 AM to 7:00 PM',
          callNumber: AppConfig.supportPhone,
          whatsappNumber: AppConfig.supportWhatsApp,
        );

    final waDigits = settings.whatsappNumber.replaceAll(RegExp(r'\D'), '');

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StudentHeroBanner(
            badgeText: 'Student Support Desk',
            title: settings.centerName,
            subtitle: settings.timings,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (settings.address.isNotEmpty)
                    _SupportRow(
                      icon: Icons.location_on_rounded,
                      color: AppColors.primary,
                      label: 'Center Address',
                      value: settings.address,
                    ),
                  _SupportRow(
                    icon: Icons.phone_rounded,
                    color: AppColors.success,
                    label: 'Call Helpline',
                    value: settings.callNumber,
                  ),
                  _SupportRow(
                    icon: Icons.chat_rounded,
                    color: const Color(0xFF16A34A),
                    label: 'WhatsApp Number',
                    value: settings.whatsappNumber,
                  ),
                  if (settings.supportEmail.isNotEmpty)
                    _SupportRow(
                      icon: Icons.email_rounded,
                      color: AppColors.secondary,
                      label: 'Support Email',
                      value: settings.supportEmail,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _launch(context, Uri.parse('tel:${settings.callNumber}')),
            icon: const Icon(Icons.call_rounded),
            label: Text('Call (${settings.callNumber})'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => _launch(context, Uri.parse('https://wa.me/$waDigits')),
            icon: const Icon(Icons.chat_rounded),
            label: const Text('Chat on WhatsApp'),
          ),
        ],
      ),
    );
  }
}

class _SupportRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _SupportRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
