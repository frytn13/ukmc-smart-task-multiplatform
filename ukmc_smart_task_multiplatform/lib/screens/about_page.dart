import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListView(
      key: const Key('about-scroll'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'About',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(AppConfig.appName, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                const Text('Versi ${AppConfig.appVersion}'),
                const SizedBox(height: 16),
                const Text(
                  'Aplikasi pengelolaan tugas berbasis '
                  'Flutter untuk Android dan Web.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Praktikum Pertemuan 15\n'
                  'Pemrograman Basis Mobile\n'
                  'Program Studi Informatika\n'
                  'Universitas Katolik Musi Charitas',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Multi-Platform Checklist', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const _CapabilityTile(
          icon: Icons.android,
          title: 'Android APK',
          description:
              'Touch-first UI, Android SDK 36, '
              'dan target APK release dengan API HTTPS.',
        ),
        const _CapabilityTile(
          icon: Icons.language,
          title: 'Flutter Web',
          description:
              'Browser, mouse, keyboard, responsive UI, '
              'dan target deployment build/web.',
        ),
        const _CapabilityTile(
          icon: Icons.sync,
          title: 'Data Sinkron',
          description:
              'Android dan Web menggunakan '
              'REST API dan database yang sama.',
        ),
        const _CapabilityTile(
          icon: Icons.extension,
          title: 'Platform Specific',
          description:
              'Fitur hardware tertentu memerlukan '
              'pengecekan platform dan capability.',
        ),
        const SizedBox(height: 24),
        Text('Teknologi', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text('Flutter')),
            Chip(label: Text('Dart')),
            Chip(label: Text('Material 3')),
            Chip(label: Text('PHP')),
            Chip(label: Text('MariaDB / MySQL')),
            Chip(label: Text('REST API')),
            Chip(label: Text('JSON')),
          ],
        ),
      ],
    );
  }
}

class _CapabilityTile extends StatelessWidget {
  const _CapabilityTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon, color: theme.colorScheme.primary),
          title: Text(title),
          subtitle: Text(description),
        ),
      ),
    );
  }
}
