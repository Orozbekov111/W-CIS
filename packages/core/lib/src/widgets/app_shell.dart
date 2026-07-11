import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Таб нижней навигации: маршрут фичи + вид. Список подаёт приложение —
/// ядро экранов не знает (движок/сборка, эталон §10.4).
final class AppShellTab {
  const AppShellTab({
    required this.route,
    required this.icon,
    required this.label,
  });

  final PageRouteInfo route;
  final IconData icon;
  final String label;
}

/// Каркас приложения: AutoTabsScaffold + офлайн-баннер над контентом.
/// isOffline поднимает connectivity-слой приложения (sync, этап 3).
class AppShell extends StatelessWidget {
  const AppShell({
    required this.tabs,
    this.isOffline = false,
    this.offlineMessage = '',
    super.key,
  });

  final List<AppShellTab> tabs;
  final bool isOffline;
  final String offlineMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isOffline && offlineMessage.isNotEmpty)
          MqOfflineBanner(message: offlineMessage),
        Expanded(
          child: AutoTabsScaffold(
            routes: [for (final tab in tabs) tab.route],
            bottomNavigationBuilder: (_, tabsRouter) => NavigationBar(
              selectedIndex: tabsRouter.activeIndex,
              onDestinationSelected: tabsRouter.setActiveIndex,
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
