import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../controllers/task_controller.dart';
import '../screens/about_page.dart';
import '../screens/dashboard_page.dart';
import '../screens/tasks_page.dart';
import '../services/task_api_service.dart';

class ResponsiveShell extends StatefulWidget {
  const ResponsiveShell({super.key, this.api});

  final TaskApiService? api;

  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  late final TaskApiService _api;

  late final TaskController _controller;

  int _selectedIndex = 0;

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    NavigationDestination(
      icon: Icon(Icons.task_alt_outlined),
      selectedIcon: Icon(Icons.task_alt),
      label: 'Tasks',
    ),
    NavigationDestination(
      icon: Icon(Icons.info_outline),
      selectedIcon: Icon(Icons.info),
      label: 'About',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _api = widget.api ?? TaskApiService();

    _controller = TaskController(_api);

    unawaited(_controller.refresh());
  }

  @override
  void dispose() {
    _controller.dispose();

    if (widget.api == null) {
      _api.close();
    }

    super.dispose();
  }

  void _selectPage(int index) {
    if (_selectedIndex == index) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildPage() {
    return switch (_selectedIndex) {
      0 => DashboardPage(
        controller: _controller,
        onOpenTasks: () => _selectPage(1),
      ),
      1 => TasksPage(controller: _controller),
      _ => const AboutPage(),
    };
  }

  Widget _buildContent(BuildContext context) {
    final String? message = _controller.mutationError ?? _controller.loadError;

    final bool showError = message != null && !_controller.isBusy;

    return Column(
      children: [
        if (_controller.isBusy)
          const LinearProgressIndicator(key: Key('global-loading')),

        if (showError)
          _ErrorPanel(
            message: message,
            onRetry: () {
              unawaited(_controller.refresh());
            },
          ),

        Expanded(child: _buildPage()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final bool useRail =
                constraints.maxWidth >= AppConfig.navigationBreakpoint;

            final Widget content = _buildContent(context);

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF193B60),
                foregroundColor: Colors.white,
                title: const Text(AppConfig.appName),
                actions: [
                  IconButton(
                    key: const Key('global-refresh'),
                    tooltip: 'Muat ulang data',
                    onPressed: _controller.isBusy
                        ? null
                        : () {
                            unawaited(_controller.refresh());
                          },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              body: SafeArea(
                child: useRail
                    ? Row(
                        children: [
                          NavigationRail(
                            key: const Key('navigation-rail'),
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: _selectPage,
                            labelType: NavigationRailLabelType.all,
                            destinations: [
                              for (final NavigationDestination destination
                                  in _destinations)
                                NavigationRailDestination(
                                  icon: destination.icon,
                                  selectedIcon: destination.selectedIcon,
                                  label: Text(destination.label),
                                ),
                            ],
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(child: content),
                        ],
                      )
                    : content,
              ),
              bottomNavigationBar: useRail
                  ? null
                  : NavigationBar(
                      key: const Key('navigation-bar'),
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectPage,
                      destinations: _destinations,
                    ),
            );
          },
        );
      },
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: colors.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextButton(
            key: const Key('retry-load'),
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
