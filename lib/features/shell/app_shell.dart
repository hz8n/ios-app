import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/layout.dart';
import '../../state/app_store.dart';
import '../account/account_screen.dart';
import '../admin/admin_screen.dart';
import '../common/app_menu.dart';
import '../common/notifications_screen.dart';
import '../common/search_screen.dart';
import '../competitions/competitions_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../requests/requests_screen.dart';
import '../workspace/workspace_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    final pages = [
      HomeScreen(onNavigate: _select),
      ExploreScreen(onNavigate: _select),
      const CompetitionsScreen(),
      const RequestsScreen(),
      AccountScreen(onNavigate: _select),
    ];

    final content = Column(
      children: [
        _TopBar(
          onSearch: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
          onNotifications: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          ),
          onMenu: () => showAppMenuSheet(context),
          showSearchField: wide,
        ),
        Expanded(
          child: IndexedStack(index: _index, children: pages),
        ),
      ],
    );

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: wide
              ? Row(
                  children: [
                    _SideRail(index: _index, onSelect: _select),
                    Expanded(child: content),
                  ],
                )
              : content,
        ),
        bottomNavigationBar: wide
            ? null
            : _BottomBar(
                index: _index,
                onSelect: _select,
                labels: [
                  l10n.t('navHome'),
                  l10n.t('navExplore'),
                  l10n.t('navCompetitions'),
                  l10n.t('navRequests'),
                  l10n.t('navAccount'),
                ],
              ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onSearch,
    required this.onNotifications,
    required this.onMenu,
    required this.showSearchField,
  });

  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final VoidCallback onMenu;
  final bool showSearchField;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;

    return ContentWidth(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.electricGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.32),
                  blurRadius: 16,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.primary,
                  child: Icon(
                    Icons.smart_toy_rounded,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ROBOT IT',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.1,
                ),
              ),
              Text(
                store.l10n.t('demoMode'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryBright,
                  fontSize: 9,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (showSearchField) ...[
            InkWell(
              onTap: onSearch,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 240,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: AppColors.textFaint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.t('searchHint'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textFaint),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          RoundAction(
            icon: Icons.search_rounded,
            onTap: onSearch,
            tooltip: l10n.t('searchTitle'),
          ),
          const SizedBox(width: 7),
          RoundAction(
            icon: Icons.notifications_none_rounded,
            onTap: onNotifications,
            tooltip: l10n.t('notificationsTitle'),
            badge: CountBadge(count: store.unreadNotificationsCount),
          ),
          const SizedBox(width: 7),
          GestureDetector(
            onTap: onMenu,
            child: AppAvatar(
              name: store.userName,
              size: 38,
              colorIndex: 7,
              ring: true,
              badge: store.isAdmin
                  ? const _RoleDot(color: AppColors.pink)
                  : store.isStaff
                  ? const _RoleDot(color: AppColors.cyan)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleDot extends StatelessWidget {
  const _RoleDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.background, width: 2),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.onSelect,
    required this.labels,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<String> labels;

  static const _icons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.emoji_events_rounded,
    Icons.receipt_long_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.55),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.055)),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: List.generate(labels.length, (i) {
                  final selected = i == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onSelect(i),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: selected
                              ? Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.22,
                                  ),
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _icons[i],
                              size: 21,
                              color: selected
                                  ? AppColors.primaryBright
                                  : AppColors.textFaint,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                height: 1.2,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected
                                    ? AppColors.primaryBright
                                    : AppColors.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const _icons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.emoji_events_rounded,
    Icons.receipt_long_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final labels = [
      l10n.t('navHome'),
      l10n.t('navExplore'),
      l10n.t('navCompetitions'),
      l10n.t('navRequests'),
      l10n.t('navAccount'),
    ];

    return Container(
      width: 236,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.018),
        border: Border(
          left: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          right: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ROBOT IT',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.t('appTagline'),
                      maxLines: 2,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textFaint, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              for (var i = 0; i < labels.length; i++) ...[
                _RailItem(
                  icon: _icons[i],
                  label: labels[i],
                  selected: index == i,
                  onTap: () => onSelect(i),
                ),
                const SizedBox(height: 5),
              ],
              const SizedBox(height: 10),
              Divider(color: Colors.white.withValues(alpha: 0.05)),
              const SizedBox(height: 10),
              _RailItem(
                icon: Icons.space_dashboard_rounded,
                label: l10n.t('workspaceTitle'),
                selected: false,
                muted: !store.isStaff,
                onTap: () {
                  if (!store.isStaff) {
                    showPersonaSheet(context);
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WorkspaceScreen(),
                    ),
                  );
                },
              ),
              _RailItem(
                icon: Icons.admin_panel_settings_rounded,
                label: l10n.t('adminTitle'),
                selected: false,
                muted: !store.isAdmin,
                onTap: () {
                  if (!store.isAdmin) {
                    showPersonaSheet(context);
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminScreen(),
                    ),
                  );
                },
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => showPersonaSheet(context),
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.035),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Row(
                    children: [
                      AppAvatar(
                        name: store.userName,
                        size: 36,
                        colorIndex: 7,
                        ring: true,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              l10n.role(store.role),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.textFaint,
                                    fontSize: 9.5,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.swap_horiz_rounded,
                        size: 17,
                        color: AppColors.textFaint,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primaryBright
        : muted
        ? AppColors.textFaint
        : AppColors.textMuted;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            border: selected
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.24))
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBright,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
