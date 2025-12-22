import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/screens/dashboard/builder_dashboard.dart';
import 'package:infravision/screens/dashboard/contractor_dashboard.dart';
import 'package:infravision/screens/dashboard/admin_dashboard.dart';
import 'package:infravision/screens/projects/projects_screen.dart';
import 'package:infravision/screens/tasks/tasks_screen.dart';
import 'package:infravision/screens/map/map_screen.dart';
import 'package:infravision/screens/profile/more_screen.dart';

final currentTabProvider =
    NotifierProvider<CurrentTabNotifier, int>(() => CurrentTabNotifier());

class CurrentTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);
    final currentUser = ref.watch(currentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Widget> screens = [
      _getDashboardForRole(currentUser.role),
      const ProjectsScreen(),
      const TasksScreen(),
      const MapScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentTab,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          ref.read(currentTabProvider.notifier).setTab(index);
        },
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.2),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined,
                color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.dashboard, color: colorScheme.primary),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_outlined,
                color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.business, color: colorScheme.primary),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_outlined,
                color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.task, color: colorScheme.primary),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined,
                color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.map, color: colorScheme.primary),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu,
                color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.menu, color: colorScheme.primary),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _getDashboardForRole(UserRole role) {
    switch (role) {
      case UserRole.BUILDER:
        return const BuilderDashboard();
      case UserRole.CONTRACTOR:
        return const ContractorDashboard();
      case UserRole.ADMIN:
        return const AdminDashboard();
    }
  }
}
