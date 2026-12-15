import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../controllers/task_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.controller,
    required this.onOpenTasks,
  });

  final TaskController controller;

  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final ThemeData theme = Theme.of(context);

    final String platform = kIsWeb
        ? 'Flutter Web'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'Flutter Android'
        : 'Flutter ${defaultTargetPlatform.name}';

    final bool expanded = screenSize.width >= AppConfig.navigationBreakpoint;

    final bool showWideStatistics =
        screenSize.width >= AppConfig.statisticsBreakpoint;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool twoColumns =
            constraints.maxWidth >= AppConfig.dashboardColumnsBreakpoint;

        final double contentWidth = (constraints.maxWidth - 32)
            .clamp(0.0, double.infinity)
            .toDouble();

        final double cardWidth = twoColumns
            ? (contentWidth - 12) / 2
            : contentWidth;

        final List<Widget> informationCards = [
          _InformationCard(
            icon: Icons.devices,
            title: 'Platform',
            description: platform,
          ),
          _InformationCard(
            icon: Icons.aspect_ratio,
            title: 'Responsive UI',
            description:
                '${screenSize.width.toStringAsFixed(0)} × '
                '${screenSize.height.toStringAsFixed(0)} px'
                ' · ${expanded ? 'Expanded' : 'Compact'}',
          ),
          const _InformationCard(
            icon: Icons.sync,
            title: 'Shared REST API',
            description: 'Android dan Web menggunakan database yang sama.',
          ),
          const _InformationCard(
            icon: Icons.rocket_launch,
            title: 'Deployment',
            description: 'Target: APK release dan Flutter Web.',
          ),
        ];

        final List<Widget> statistics = [
          _StatisticCard(
            label: 'Total tugas',
            value: controller.hasLoaded
                ? controller.totalCount.toString()
                : '—',
            icon: Icons.assignment_outlined,
          ),
          _StatisticCard(
            label: 'Belum selesai',
            value: controller.hasLoaded
                ? controller.incompleteCount.toString()
                : '—',
            icon: Icons.pending_actions,
          ),
          _StatisticCard(
            label: 'Selesai',
            value: controller.hasLoaded
                ? controller.completedCount.toString()
                : '—',
            icon: Icons.check_circle_outline,
          ),
        ];

        return ListView(
          key: const Key('dashboard-scroll'),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Dashboard',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ringkasan aktivitas dan pengelolaan tugas.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text('Statistik tugas', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),

            if (showWideStatistics)
              Row(
                key: const Key('statistics-wide'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < statistics.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: statistics[i]),
                  ],
                ],
              )
            else
              Column(
                key: const Key('statistics-compact'),
                children: [
                  for (final Widget card in statistics)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: card,
                    ),
                ],
              ),

            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progres penyelesaian',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (controller.hasLoaded) ...[
                      Text(
                        '${(controller.completionRate * 100).round()}%',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: controller.completionRate,
                        minHeight: 8,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${controller.completedCount} dari '
                        '${controller.totalCount} tugas selesai',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.overdueCount} tugas '
                        'melewati deadline',
                      ),
                      Text(
                        '${controller.highPriorityCount} tugas '
                        'prioritas tinggi belum selesai',
                      ),
                    ] else
                      const Text('Data tugas belum tersedia.'),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: onOpenTasks,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Kelola tugas'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Informasi aplikasi', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final Widget card in informationCards)
                  SizedBox(width: cardWidth, child: card),
              ],
            ),
            const SizedBox(height: 16),
            if (controller.lastSyncedAt != null)
              Text(
                'Sinkronisasi terakhir: '
                '${_formatSync(controller.lastSyncedAt!)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        );
      },
    );
  }

  String _formatSync(DateTime value) {
    final DateTime local = value.toLocal();

    String twoDigits(int number) {
      return number.toString().padLeft(2, '0');
    }

    return '${twoDigits(local.day)}/'
        '${twoDigits(local.month)}/'
        '${local.year} '
        '${twoDigits(local.hour)}:'
        '${twoDigits(local.minute)}:'
        '${twoDigits(local.second)}';
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const SizedBox(width: 8),
            Text(
              value,
              key: ValueKey<String>('stat-$label'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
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

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
