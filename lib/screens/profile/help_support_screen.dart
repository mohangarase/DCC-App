import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';

class HelpSupportScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
                    AppConfig.fullName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text('Mon - Sat: 8:00 AM to 7:00 PM'),
                  const SizedBox(height: 4),
                  const Text('Support Phone: ${AppConfig.supportPhone}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _launch(context, Uri.parse('tel:${AppConfig.supportPhone}')),
            icon: const Icon(Icons.call_rounded),
            label: const Text('Call Dakshita Computer Center'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _launch(context, Uri.parse('https://wa.me/${AppConfig.supportWhatsApp}')),
            icon: const Icon(Icons.chat_rounded),
            label: const Text('WhatsApp Support'),
          ),
        ],
      ),
    );
  }
}
