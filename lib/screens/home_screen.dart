import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/compression_provider.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _sidebarCollapsed = false;

  final _navItems = const [
    _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
    _NavItem(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'History'),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 768;

    final screen = [
      const DashboardScreen(),
      const HistoryScreen(),
    ][_selectedIndex];

    if (isMobile) {
      return _MobileLayout(
        selectedIndex: _selectedIndex,
        navItems: _navItems,
        onNavTap: (i) => setState(() => _selectedIndex = i),
        child: screen,
      );
    }

    return _DesktopLayout(
      selectedIndex: _selectedIndex,
      navItems: _navItems,
      collapsed: _sidebarCollapsed,
      onNavTap: (i) => setState(() => _selectedIndex = i),
      onToggleCollapse: () =>
          setState(() => _sidebarCollapsed = !_sidebarCollapsed),
      child: screen,
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ── Desktop layout with sidebar ───────────────────────────────────
class _DesktopLayout extends StatelessWidget {
  final int selectedIndex;
  final List<_NavItem> navItems;
  final bool collapsed;
  final ValueChanged<int> onNavTap;
  final VoidCallback onToggleCollapse;
  final Widget child;

  const _DesktopLayout({
    required this.selectedIndex,
    required this.navItems,
    required this.collapsed,
    required this.onNavTap,
    required this.onToggleCollapse,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final sidebarW = collapsed ? 68.0 : 220.0;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: sidebarW,
            color: AppColors.surface,
            child: Column(
              children: [
                // Logo
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.symmetric(
                      horizontal: collapsed ? 12 : 20, vertical: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.violet, AppColors.cyan],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.compress,
                            color: Colors.white, size: 18),
                      ),
                      if (!collapsed) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ImageSqueeze',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                Container(height: 1, color: AppColors.surfaceBorder),
                const SizedBox(height: 12),

                // Nav items
                ...navItems.asMap().entries.map((e) {
                  final i = e.key;
                  final item = e.value;
                  final selected = selectedIndex == i;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 2),
                    child: InkWell(
                      onTap: () => onNavTap(i),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: EdgeInsets.symmetric(
                          horizontal: collapsed ? 14 : 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.violetDim
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              color: selected
                                  ? AppColors.violetLight
                                  : AppColors.textMuted,
                              size: 20,
                            ),
                            if (!collapsed) ...[
                              const SizedBox(width: 10),
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: selected
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const Spacer(),

                // User + logout
                Container(height: 1, color: AppColors.surfaceBorder),
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: collapsed ? 10 : 14, vertical: 14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.violetDim,
                        child: Text(
                          _initials(auth.user?['full_name'] ?? '?'),
                          style: const TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            color: AppColors.violetLight,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!collapsed) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                auth.user?['full_name'] ?? '',
                                style: const TextStyle(
                                  fontFamily: 'SpaceGrotesk',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout,
                              color: AppColors.textMuted, size: 18),
                          onPressed: () => auth.logout(),
                          tooltip: 'Sign out',
                        ),
                      ],
                    ],
                  ),
                ),

                // Collapse toggle
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: IconButton(
                    icon: Icon(
                      collapsed
                          ? Icons.chevron_right
                          : Icons.chevron_left,
                      color: AppColors.textMuted,
                    ),
                    onPressed: onToggleCollapse,
                    tooltip: collapsed ? 'Expand' : 'Collapse',
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Container(width: 1, color: AppColors.surfaceBorder),

          // Main content
          Expanded(
            child: ClipRect(child: child),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts.last[0]).toUpperCase();
  }
}

// ── Mobile layout with bottom nav ────────────────────────────────
class _MobileLayout extends StatelessWidget {
  final int selectedIndex;
  final List<_NavItem> navItems;
  final ValueChanged<int> onNavTap;
  final Widget child;

  const _MobileLayout({
    required this.selectedIndex,
    required this.navItems,
    required this.onNavTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.violet, AppColors.cyan],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.compress, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            const Text('ImageSqueeze',
                style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 20, color: AppColors.textMuted),
            onPressed: () => auth.logout(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.surfaceBorder, height: 1),
        ),
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onNavTap,
          backgroundColor: Colors.transparent,
          indicatorColor: AppColors.violetDim,
          destinations: navItems
              .map((item) => NavigationDestination(
                    icon: Icon(item.icon, color: AppColors.textMuted),
                    selectedIcon:
                        Icon(item.activeIcon, color: AppColors.violetLight),
                    label: item.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}
