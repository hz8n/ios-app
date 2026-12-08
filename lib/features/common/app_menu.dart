import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../admin/admin_screen.dart';
import '../common/notifications_screen.dart';
import '../common/search_screen.dart';
import '../common/website_screen.dart';
import '../workspace/workspace_screen.dart';

Future<void> showPersonaSheet(BuildContext context) {
  final store = context.read<AppStore>();
  return showAppSheet<void>(context, child: _PersonaSheet(store: store));
}

class _PersonaSheet extends StatelessWidget {
  const _PersonaSheet({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('personaTitle'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.t('personaSubtitle'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final role in UserRole.values) ...[
            _PersonaTile(
              role: role,
              selected: store.role == role,
              description: switch (role) {
                UserRole.guest => l10n.t('personaGuestDesc'),
                UserRole.client => l10n.t('personaClientDesc'),
                UserRole.member => l10n.t('personaMemberDesc'),
                UserRole.lead => l10n.t('personaLeadDesc'),
                UserRole.admin => l10n.t('personaAdminDesc'),
              },
              onTap: () async {
                await store.setRole(role);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                showAppSnack(
                  context,
                  '${l10n.t('switchPersona')} · ${l10n.role(role)}',
                );
              },
            ),
            const SizedBox(height: 9),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.science_rounded,
                size: 13,
                color: AppColors.textFaint,
              ),
              const SizedBox(width: 5),
              Text(
                l10n.t('demoPersonaHint'),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textFaint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonaTile extends StatelessWidget {
  const _PersonaTile({
    required this.role,
    required this.selected,
    required this.description,
    required this.onTap,
  });

  final UserRole role;
  final bool selected;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final color = AppUtils.roleColor(role);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(AppUtils.roleIcon(role), color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.l10n.role(role),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: color, size: 21)
              else
                Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textFaint,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showAppMenuSheet(BuildContext context) {
  final store = context.read<AppStore>();
  return showAppSheet<void>(context, child: _AppMenuSheet(store: store));
}

class _AppMenuSheet extends StatelessWidget {
  const _AppMenuSheet({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                name: store.userName,
                size: 54,
                colorIndex: 7,
                ring: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.userName,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        RoleBadge(
                          role: store.role,
                          label: l10n.role(store.role),
                        ),
                        const SizedBox(width: 6),
                        if (store.isSignedIn)
                          MetaChip(
                            label:
                                '${AppUtils.number(store.userPoints)} ${l10n.t('pointsShort')}',
                            icon: Icons.bolt_rounded,
                            color: AppColors.amber,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _MenuTile(
            icon: Icons.switch_account_rounded,
            label: l10n.t('switchPersona'),
            color: AppColors.primaryBright,
            onTap: () {
              Navigator.of(context).pop();
              showPersonaSheet(context);
            },
          ),
          _MenuTile(
            icon: Icons.search_rounded,
            label: l10n.t('searchTitle'),
            color: AppColors.blue,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
              );
            },
          ),
          _MenuTile(
            icon: Icons.notifications_rounded,
            label: l10n.t('notificationsTitle'),
            color: AppColors.amber,
            badge: store.unreadNotificationsCount,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          if (store.isStaff)
            _MenuTile(
              icon: Icons.space_dashboard_rounded,
              label: l10n.t('workspaceTitle'),
              color: AppColors.cyan,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WorkspaceScreen(),
                  ),
                );
              },
            ),
          if (store.isAdmin)
            _MenuTile(
              icon: Icons.admin_panel_settings_rounded,
              label: l10n.t('adminTitle'),
              color: AppColors.pink,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AdminScreen()),
                );
              },
            ),
          _MenuTile(
            icon: Icons.language_rounded,
            label: l10n.t('websiteTitle'),
            color: AppColors.emerald,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WebsiteScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.science_rounded,
                  size: 16,
                  color: AppColors.primaryBright,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.t('demoPersonaHint'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 19, color: color),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (badge > 0) CountBadge(count: badge),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_left_rounded,
                  size: 19,
                  color: AppColors.textFaint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
