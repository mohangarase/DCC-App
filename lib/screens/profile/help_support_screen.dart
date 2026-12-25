import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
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
          address: '',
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    settings.centerName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (settings.address.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(settings.address),
                  ],
                  const SizedBox(height: 6),
                  Text(settings.timings),
                  const SizedBox(height: 4),
                  Text('Support Phone: ${settings.callNumber}'),
                  if (settings.supportEmail.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Email: ${settings.supportEmail}'),
                  ],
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
          OutlinedButton.icon(
            onPressed: () => _launch(context, Uri.parse('https://wa.me/$waDigits')),
            icon: const Icon(Icons.chat_rounded),
            label: const Text('WhatsApp Support'),
          ),
        ],
      ),
    );
  }
}
