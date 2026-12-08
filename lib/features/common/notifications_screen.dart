import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _filter = 0;

  static const _filters = <({String key, IconData icon})>[
    (key: 'filterAll', icon: Icons.apps_rounded),
    (key: 'notifRequests', icon: Icons.receipt_long_rounded),
    (key: 'notifProjects', icon: Icons.rocket_launch_rounded),
    (key: 'notifCoupons', icon: Icons.local_offer_rounded),
    (key: 'notifCompetition', icon: Icons.emoji_events_rounded),
    (key: 'notifSystem', icon: Icons.notifications_active_rounded),
  ];

  String? _activeCategory(int filter) => switch (filter) {
    1 => 'requests',
    2 => 'projects',
    3 => 'coupons',
    4 => 'competition',
    5 => 'system',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final category = _activeCategory(_filter);
    final items =
        store.notifications
            .where((item) => category == null || item.category == category)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final unread = store.unreadNotificationsCount;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeader(
                  title: l10n.t('notificationsTitle'),
                  subtitle: l10n.t('notificationsSubtitle'),
                  onBack: () => Navigator.of(context).pop(),
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                  actions: [
                    if (unread > 0)
                      RoundAction(
                        icon: Icons.done_all_rounded,
                        onTap: () {
                          store.markAllNotificationsRead();
                          showAppSnack(context, l10n.t('allRead'));
                        },
                        tooltip: l10n.t('markAllRead'),
                        badge: CountBadge(count: unread),
                      ),
                  ],
                ),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  radius: 20,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.17),
                      AppColors.cyan.withValues(alpha: 0.05),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$unread ${l10n.t('unread')}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${store.notifications.length} ${l10n.t('notificationsTitle')}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: store.notificationsEnabled,
                        activeTrackColor: AppColors.primary,
                        onChanged: (value) async {
                          await store.setNotificationsEnabled(value);
                          if (!context.mounted) return;
                          showAppSnack(context, l10n.t('notificationsChanged'));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final item = _filters[index];
                      final selected = _filter == index;
                      final count = index == 0
                          ? store.notifications.length
                          : store.notifications
                                .where(
                                  (n) => n.category == _activeCategory(index),
                                )
                                .length;
                      return _NotificationFilter(
                        icon: item.icon,
                        label: l10n.t(item.key),
                        count: count,
                        selected: selected,
                        onTap: () => setState(() => _filter = index),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: items.isEmpty
                      ? EmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: category == null
                              ? l10n.t('emptyNotificationsTitle')
                              : l10n.t('notificationsEmptyFilter'),
                          body: l10n.t('emptyNotificationsBody'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 28),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _NotificationTile(
                              item: item,
                              onTap: () {
                                store.markNotificationRead(item.id);
                                _showDetails(context, store, item);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetails(
    BuildContext context,
    AppStore store,
    AppNotification item,
  ) {
    final l10n = store.l10n;
    final color = _categoryColor(item.category);
    showAppSheet<void>(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Icon(
                    _categoryIcon(item.category),
                    color: color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MetaChip(
                        label: _categoryLabel(store, item.category),
                        color: color,
                        dense: true,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.title(store.language),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              item.body(store.language),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(height: 1.75),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: AppColors.textFaint,
                ),
                const SizedBox(width: 6),
                Text(
                  '${l10n.date(item.date)} · ${l10n.relativeDate(item.date)}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.t('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _categoryColor(String category) => switch (category) {
  'requests' => AppColors.blue,
  'projects' => AppColors.cyan,
  'coupons' => AppColors.emerald,
  'competition' => AppColors.amber,
  'system' => AppColors.pink,
  _ => AppColors.primaryBright,
};

IconData _categoryIcon(String category) => switch (category) {
  'requests' => Icons.receipt_long_rounded,
  'projects' => Icons.rocket_launch_rounded,
  'coupons' => Icons.local_offer_rounded,
  'competition' => Icons.emoji_events_rounded,
  'system' => Icons.settings_rounded,
  _ => Icons.notifications_rounded,
};

String _categoryLabel(AppStore store, String category) => switch (category) {
  'requests' => store.l10n.t('notifRequests'),
  'projects' => store.l10n.t('notifProjects'),
  'coupons' => store.l10n.t('notifCoupons'),
  'competition' => store.l10n.t('notifCompetition'),
  _ => store.l10n.t('notifSystem'),
};

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final color = _categoryColor(item.category);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      onTap: onTap,
      borderColor: item.isRead ? null : color.withValues(alpha: 0.3),
      color: item.isRead ? null : color.withValues(alpha: 0.055),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_categoryIcon(item.category), size: 20, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title(store.language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: item.isRead
                              ? FontWeight.w700
                              : FontWeight.w900,
                        ),
                      ),
                    ),
                    if (!item.isRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 7,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.body(store.language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.55,
                    color: item.isRead
                        ? AppColors.textMuted
                        : AppColors.textSoft,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    MetaChip(
                      label: _categoryLabel(store, item.category),
                      color: color,
                      dense: true,
                    ),
                    const Spacer(),
                    Text(
                      l10n.relativeDate(item.date),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textFaint, fontSize: 9.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationFilter extends StatelessWidget {
  const _NotificationFilter({
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryBright : AppColors.textMuted;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.035),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.38)
                  : Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
