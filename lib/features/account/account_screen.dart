import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../admin/admin_screen.dart';
import '../common/app_menu.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';
import '../common/notifications_screen.dart';
import '../common/website_screen.dart';
import '../workspace/workspace_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  int _tab = 0;
  bool _showFavoriteServices = true;

  static const _tabs = <({IconData icon, String key})>[
    (icon: Icons.person_rounded, key: 'profile'),
    (icon: Icons.favorite_rounded, key: 'favorites'),
    (icon: Icons.local_offer_rounded, key: 'coupons'),
    (icon: Icons.settings_rounded, key: 'settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
    final record = _findRecord(store);

    return SingleChildScrollView(
      key: const PageStorageKey('account-scroll'),
      padding: EdgeInsets.only(bottom: wide ? 32 : 112),
      child: ContentWidth(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('accountTitle'),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.t('accountSubtitle'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                RoundAction(
                  icon: Icons.switch_account_rounded,
                  onTap: () => showPersonaSheet(context),
                  tooltip: l10n.t('switchPersona'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (store.isSignedIn)
              _ProfileHero(
                store: store,
                record: record,
                onEdit: () => _editProfile(context, store),
              )
            else
              _GuestGate(store: store),
            if (store.isSignedIn) ...[
              const SizedBox(height: 12),
              _StatsStrip(store: store),
              const SizedBox(height: 16),
              _AccountTabBar(
                labels: [for (final tab in _tabs) l10n.t(tab.key)],
                icons: [for (final tab in _tabs) tab.icon],
                index: _tab,
                onChanged: (index) => setState(() => _tab = index),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey<int>(_tab),
                  child: switch (_tab) {
                    0 => _buildProfile(context, store, record),
                    1 => _buildFavorites(context, store),
                    2 => _buildCoupons(context, store),
                    _ => _buildSettings(context, store),
                  },
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              _buildSettings(context, store),
            ],
          ],
        ),
      ),
    );
  }

  UserRecord? _findRecord(AppStore store) {
    for (final user in store.users) {
      if (user.email.toLowerCase() == store.userEmail.toLowerCase()) {
        return user;
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  Widget _buildProfile(
    BuildContext context,
    AppStore store,
    UserRecord? record,
  ) {
    final l10n = store.l10n;
    final completion = _completion(store);
    return Column(
      key: const ValueKey('account-profile'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(17),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(
                icon: Icons.badge_rounded,
                title: l10n.t('personalInfo'),
                color: AppColors.primaryBright,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.mail_rounded,
                label: l10n.t('email'),
                value: store.userEmail.isEmpty ? '—' : store.userEmail,
                color: AppColors.blue,
              ),
              _InfoRow(
                icon: Icons.verified_user_rounded,
                label: l10n.t('userRole'),
                value: l10n.role(store.role),
                color: AppColors.amber,
              ),
              if (store.userDepartmentId != null)
                _InfoRow(
                  icon: Icons.account_tree_rounded,
                  label: l10n.t('department'),
                  value: l10n.department(
                    store.userDepartmentId!,
                    store.departments,
                  ),
                  color: AppColors.cyan,
                ),
              if (record != null)
                _InfoRow(
                  icon: Icons.calendar_month_rounded,
                  label: l10n.t('memberSinceLabel'),
                  value: l10n.date(record.joinedAt),
                  color: AppColors.emerald,
                ),
              _InfoRow(
                icon: Icons.bolt_rounded,
                label: l10n.t('pointsBalance'),
                value: '${store.userPoints} ${l10n.t('points')}',
                color: AppColors.pink,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.all(17),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CardTitle(
                    icon: Icons.auto_stories_rounded,
                    title: l10n.t('bio'),
                    color: AppColors.pink,
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _editProfile(context, store),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 14),
                    label: Text(l10n.t('edit')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                store.userBio.isEmpty ? l10n.t('bioHint') : store.userBio,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  height: 1.7,
                  color: store.userBio.isEmpty
                      ? AppColors.textFaint
                      : AppColors.textSoft,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: store.userSkills.isEmpty
                    ? [
                        Text(
                          l10n.t('noSkills'),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.textFaint),
                        ),
                      ]
                    : [
                        for (final skill in store.userSkills)
                          MetaChip(
                            label: skill,
                            color: AppColors.primaryBright,
                            dense: true,
                          ),
                      ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    l10n.t('profileCompletion'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  Text(
                    '$completion%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: completion / 100,
                  minHeight: 5,
                  backgroundColor: AppColors.outlineSoft,
                  valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.t('quickLinks'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 9) / 2;
            final tiles = <Widget>[
              _QuickTile(
                icon: Icons.receipt_long_rounded,
                color: AppColors.primaryBright,
                title: l10n.t('myRequestsTab'),
                onTap: () => widget.onNavigate(3),
              ),
              _QuickTile(
                icon: Icons.emoji_events_rounded,
                color: AppColors.amber,
                title: l10n.t('navCompetitions'),
                onTap: () => widget.onNavigate(2),
              ),
              _QuickTile(
                icon: Icons.notifications_rounded,
                color: AppColors.blue,
                title: l10n.t('notificationsTitle'),
                badge: store.unreadNotificationsCount,
                onTap: () => _open(const NotificationsScreen()),
              ),
              _QuickTile(
                icon: Icons.language_rounded,
                color: AppColors.emerald,
                title: l10n.t('websiteTitle'),
                onTap: () => _open(const WebsiteScreen()),
              ),
              if (store.isStaff)
                _QuickTile(
                  icon: Icons.space_dashboard_rounded,
                  color: AppColors.cyan,
                  title: l10n.t('workspaceTitle'),
                  onTap: () => _open(const WorkspaceScreen()),
                )
              else
                _QuickTile(
                  icon: Icons.switch_account_rounded,
                  color: AppColors.cyan,
                  title: l10n.t('switchPersona'),
                  onTap: () => showPersonaSheet(context),
                ),
              if (store.isAdmin)
                _QuickTile(
                  icon: Icons.admin_panel_settings_rounded,
                  color: AppColors.pink,
                  title: l10n.t('adminTitle'),
                  onTap: () => _open(const AdminScreen()),
                )
              else
                _QuickTile(
                  icon: Icons.person_search_rounded,
                  color: AppColors.pink,
                  title: l10n.t('profile'),
                  onTap: () => _editProfile(context, store),
                ),
            ];
            return Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final tile in tiles) SizedBox(width: width, child: tile),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(16),
          radius: 22,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              AppColors.pink.withValues(alpha: 0.12),
              AppColors.primary.withValues(alpha: 0.05),
            ],
          ),
          borderColor: AppColors.pink.withValues(alpha: 0.2),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.sunsetGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t('aboutDeveloper'),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Al3rab',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      l10n.t('developerRole'),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.pink, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.code_rounded, color: AppColors.pink, size: 20),
            ],
          ),
        ),
      ],
    );
  }

  int _completion(AppStore store) {
    var filled = 0;
    if (store.userName.trim().isNotEmpty) filled++;
    if (store.userEmail.trim().isNotEmpty) filled++;
    if (store.userBio.trim().isNotEmpty) filled++;
    if (store.userSkills.isNotEmpty) filled++;
    if (store.role != UserRole.guest) filled++;
    return (filled / 5 * 100).round();
  }

  // ---------------------------------------------------------------------------
  // Favorites
  // ---------------------------------------------------------------------------

  Widget _buildFavorites(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    final services = store.favoriteServices;
    final projects = store.favoriteProjects;
    final showingServices = _showFavoriteServices;
    final empty = showingServices ? services.isEmpty : projects.isEmpty;

    return Column(
      key: const ValueKey('account-favorites'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _MiniTabs(
                labels: [
                  '${l10n.t('favoriteServices')} · ${services.length}',
                  '${l10n.t('favoriteProjects')} · ${projects.length}',
                ],
                index: showingServices ? 0 : 1,
                onChanged: (index) =>
                    setState(() => _showFavoriteServices = index == 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (empty)
          EmptyState(
            icon: showingServices
                ? Icons.favorite_border_rounded
                : Icons.work_outline_rounded,
            title: l10n.t('favoritesEmpty'),
            body: l10n.t('favoritesEmptyBody'),
            actionLabel: l10n.t('navExplore'),
            onAction: () => widget.onNavigate(1),
          )
        else ...[
          if (showingServices)
            for (final service in services)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ServiceCard(
                  service: service,
                  onTap: () => showServiceSheet(context, service),
                ),
              )
          else
            for (final project in projects)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProjectCard(
                  project: project,
                  onTap: () => showProjectSheet(context, project),
                ),
              ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Coupons
  // ---------------------------------------------------------------------------

  Widget _buildCoupons(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    final active = store.coupons.where((coupon) => coupon.isActive).toList();
    final inactive = store.coupons.where((coupon) => !coupon.isActive).toList();

    return Column(
      key: const ValueKey('account-coupons'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (active.isEmpty && inactive.isEmpty)
          EmptyState(
            icon: Icons.confirmation_number_outlined,
            title: l10n.t('noCoupons'),
            body: l10n.t('noCouponsBody'),
            actionLabel: l10n.t('startChallenge'),
            onAction: () => widget.onNavigate(2),
          )
        else ...[
          Row(
            children: [
              _CardTitle(
                icon: Icons.local_offer_rounded,
                title: l10n.t('activeCoupons'),
                color: AppColors.emerald,
              ),
              const Spacer(),
              MetaChip(
                label: '${active.length}',
                color: AppColors.emerald,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (active.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(14),
              radius: 18,
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.textFaint,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.t('noCouponsBody'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final coupon in active)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _CouponCard(
                  coupon: coupon,
                  active: true,
                  onCopy: () => _copyCoupon(context, store, coupon.code),
                ),
              ),
          if (inactive.isNotEmpty) ...[
            const SizedBox(height: 12),
            _CardTitle(
              icon: Icons.history_rounded,
              title: l10n.t('used'),
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 9),
            for (final coupon in inactive)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _CouponCard(
                  coupon: coupon,
                  active: false,
                  onCopy: () => _copyCoupon(context, store, coupon.code),
                ),
              ),
          ],
        ],
      ],
    );
  }

  Future<void> _copyCoupon(
    BuildContext context,
    AppStore store,
    String code,
  ) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    showAppSnack(context, store.l10n.t('couponCopied'));
  }

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  Widget _buildSettings(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    return Column(
      key: const ValueKey('account-settings'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(17),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(
                icon: Icons.palette_rounded,
                title: l10n.t('appearance'),
                color: AppColors.primaryBright,
              ),
              const SizedBox(height: 13),
              Text(
                l10n.t('language'),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _ChoiceButton(
                      label: l10n.t('arabic'),
                      selected: store.language == AppLanguage.ar,
                      onTap: () async {
                        await store.setLanguage(AppLanguage.ar);
                        if (!context.mounted) return;
                        showAppSnack(context, store.l10n.t('languageChanged'));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ChoiceButton(
                      label: l10n.t('english'),
                      selected: store.language == AppLanguage.en,
                      onTap: () async {
                        await store.setLanguage(AppLanguage.en);
                        if (!context.mounted) return;
                        showAppSnack(context, store.l10n.t('languageChanged'));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.t('theme'),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  for (final mode in AppThemeMode.values) ...[
                    Expanded(
                      child: _ChoiceButton(
                        label: l10n.theme(mode),
                        selected: store.themeMode == mode,
                        icon: switch (mode) {
                          AppThemeMode.dark => Icons.dark_mode_rounded,
                          AppThemeMode.light => Icons.light_mode_rounded,
                          AppThemeMode.system => Icons.brightness_auto_rounded,
                        },
                        onTap: () async {
                          await store.setThemeMode(mode);
                          if (!context.mounted) return;
                          showAppSnack(context, store.l10n.t('themeChanged'));
                        },
                      ),
                    ),
                    if (mode != AppThemeMode.system) const SizedBox(width: 7),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.all(17),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardTitle(
                icon: Icons.tune_rounded,
                title: l10n.t('preferences'),
                color: AppColors.cyan,
              ),
              const SizedBox(height: 6),
              _SwitchRow(
                icon: Icons.notifications_active_rounded,
                color: AppColors.amber,
                label: l10n.t('notificationsEnabled'),
                value: store.notificationsEnabled,
                onChanged: (value) async {
                  await store.setNotificationsEnabled(value);
                  if (!context.mounted) return;
                  showAppSnack(context, l10n.t('notificationsChanged'));
                },
              ),
              const Divider(height: 16),
              _SwitchRow(
                icon: Icons.contrast_rounded,
                color: AppColors.pink,
                label: l10n.t('highContrast'),
                value: store.highContrast,
                onChanged: (value) async {
                  await store.setHighContrast(value);
                  if (!context.mounted) return;
                  showAppSnack(context, l10n.t('accessibilityChanged'));
                },
              ),
              const Divider(height: 16),
              _SwitchRow(
                icon: Icons.motion_photos_off_rounded,
                color: AppColors.blue,
                label: l10n.t('reduceMotion'),
                value: store.reducedMotion,
                onChanged: (value) async {
                  await store.setReducedMotion(value);
                  if (!context.mounted) return;
                  showAppSnack(context, l10n.t('accessibilityChanged'));
                },
              ),
              const Divider(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.text_fields_rounded,
                    size: 17,
                    color: AppColors.primaryBright,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.t('fontSize'),
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '${(store.fontScale * 100).round()}%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryBright,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Slider(
                value: store.fontScale,
                min: 0.85,
                max: 1.4,
                divisions: 11,
                activeColor: AppColors.primary,
                onChanged: (value) => store.setFontScale(value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.all(17),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppLogo(size: 38),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ROBOT IT',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          '${l10n.t('version')} 1.0.0 · ${l10n.t('demoMode')}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.textFaint,
                                fontSize: 9.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  MetaChip(
                    label: l10n.t('developerCredit'),
                    color: AppColors.pink,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('aboutAppBody'),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.65),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _open(const WebsiteScreen()),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.language_rounded, size: 17),
                      label: Text(l10n.t('website')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _contactSupport(store),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.mail_rounded, size: 17),
                      label: Text(l10n.t('contactSupport')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('madeWith'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textFaint, fontSize: 9),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: store.isSignedIn
              ? OutlinedButton.icon(
                  onPressed: () => _confirmSignOut(context, store),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: AppColors.rose,
                    side: BorderSide(
                      color: AppColors.rose.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(l10n.t('signOut')),
                )
              : GradientButton(
                  label: l10n.t('signInDemo'),
                  icon: Icons.login_rounded,
                  expand: true,
                  onPressed: () async {
                    await store.setRole(UserRole.client);
                    if (!context.mounted) return;
                    showAppSnack(context, store.l10n.t('profileUpdated'));
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _contactSupport(AppStore store) async {
    final social = store.socials.where((item) => item.platform == 'email');
    if (social.isEmpty) return;
    await AppUtils.openUrl(social.first.url);
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _editProfile(BuildContext context, AppStore store) async {
    final saved = await showAppSheet<bool>(
      context,
      child: _EditProfileSheet(store: store),
    );
    if (saved == true && context.mounted) {
      showAppSnack(context, store.l10n.t('profileUpdated'));
    }
  }

  Future<void> _confirmSignOut(BuildContext context, AppStore store) async {
    final l10n = store.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.t('signOut')),
        content: Text(l10n.t('signOutBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.rose,
              minimumSize: const Size(0, 42),
            ),
            child: Text(l10n.t('signOut')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await store.signOut();
    if (!context.mounted) return;
    setState(() => _tab = 0);
    showAppSnack(context, l10n.t('signedOut'));
  }
}

// -----------------------------------------------------------------------------
// Shared account widgets
// -----------------------------------------------------------------------------

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.store,
    required this.record,
    required this.onEdit,
  });

  final AppStore store;
  final UserRecord? record;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      radius: 26,
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          AppColors.primary.withValues(alpha: 0.2),
          AppColors.cyan.withValues(alpha: 0.055),
        ],
      ),
      borderColor: AppColors.primary.withValues(alpha: 0.22),
      glow: true,
      child: Column(
        children: [
          Row(
            children: [
              AppAvatar(
                name: store.userName,
                size: 64,
                colorIndex: 7,
                ring: true,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            store.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 6),
                        MetaChip(
                          label: l10n.t('demoAccount'),
                          color: AppColors.primaryBright,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.userEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        RoleBadge(
                          role: store.role,
                          label: l10n.role(store.role),
                        ),
                        if (record != null)
                          MetaChip(
                            label:
                                '${l10n.t('memberSinceLabel')} ${record!.joinedAt.year}',
                            icon: Icons.workspace_premium_rounded,
                            color: AppColors.amber,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  minimumSize: const Size(38, 38),
                ),
                icon: const Icon(Icons.edit_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuestGate extends StatelessWidget {
  const _GuestGate({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(22),
      radius: 24,
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          AppColors.primary.withValues(alpha: 0.16),
          AppColors.amber.withValues(alpha: 0.04),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.lock_person_rounded,
              size: 29,
              color: AppColors.primaryBright,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.t('guestTitle'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('guestBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(height: 1.65),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: l10n.t('signInDemo'),
              icon: Icons.login_rounded,
              expand: true,
              onPressed: () async {
                await store.setRole(UserRole.client);
                if (!context.mounted) return;
                showAppSnack(context, l10n.t('profileUpdated'));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    final stats = [
      (
        store.userPoints,
        l10n.t('pointsBalance'),
        Icons.bolt_rounded,
        AppColors.amber,
      ),
      (
        store.requests.length,
        l10n.t('navRequests'),
        Icons.receipt_long_rounded,
        AppColors.primaryBright,
      ),
      (
        store.favoriteServiceIds.length + store.favoriteProjectIds.length,
        l10n.t('favorites'),
        Icons.favorite_rounded,
        AppColors.pink,
      ),
      (
        store.coupons.where((c) => c.isActive).length,
        l10n.t('activeCoupons'),
        Icons.local_offer_rounded,
        AppColors.emerald,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 620 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final stat in stats)
              SizedBox(
                width: width,
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(stat.$3, size: 17, color: stat.$4),
                      const SizedBox(height: 6),
                      AnimatedCounter(
                        value: stat.$1,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        stat.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textMuted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AccountTabBar extends StatelessWidget {
  const _AccountTabBar({
    required this.labels,
    required this.icons,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final List<IconData> icons;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 7),
        itemBuilder: (context, i) {
          final selected = i == index;
          final color = selected
              ? AppColors.primaryBright
              : AppColors.textMuted;
          return Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.035),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.38)
                        : Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(icons[i], size: 14, color: color),
                    const SizedBox(width: 5),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniTabs extends StatelessWidget {
  const _MiniTabs({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppColors.primary.withValues(alpha: 0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: i == index
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: i == index
                          ? AppColors.primaryBright
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      radius: 16,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 10.5),
            ),
          ),
          if (badge > 0) CountBadge(count: badge),
          const Icon(
            Icons.chevron_left_rounded,
            size: 16,
            color: AppColors.textFaint,
          ),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.coupon,
    required this.active,
    required this.onCopy,
  });

  final Coupon coupon;
  final bool active;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final color = active ? AppColors.emerald : AppColors.textFaint;
    return Opacity(
      opacity: active ? 1 : 0.65,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        radius: 18,
        borderColor: active ? color.withValues(alpha: 0.3) : null,
        color: active ? color.withValues(alpha: 0.045) : null,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: active
                    ? AppColors.emeraldGradient
                    : const LinearGradient(
                        colors: [AppColors.cardSoft, AppColors.card],
                      ),
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: Text(
                coupon.valueLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textMuted,
                  fontSize: coupon.valueLabel.length > 6 ? 12 : 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          coupon.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      MetaChip(
                        label: active
                            ? (coupon.expiresAt.isBefore(DateTime.now())
                                  ? l10n.t('expired')
                                  : l10n.t('active'))
                            : l10n.t('used'),
                        color: color,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.t('expiresOn')} ${l10n.date(coupon.expiresAt)}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted, fontSize: 9.5),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 17),
              color: active ? AppColors.emerald : AppColors.textMuted,
              tooltip: l10n.t('copyCode'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.035),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.38)
                  : Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: selected
                      ? AppColors.primaryBright
                      : AppColors.textMuted,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primaryBright
                        : AppColors.textMuted,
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.store});

  final AppStore store;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final _nameController = TextEditingController(
    text: widget.store.userName,
  );
  late final _bioController = TextEditingController(text: widget.store.userBio);
  late final _skillsController = TextEditingController(
    text: widget.store.userSkills.join(', '),
  );
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = widget.store.l10n;
    if (_nameController.text.trim().isEmpty) {
      showAppSnack(context, l10n.t('fillRequired'), error: true);
      return;
    }
    setState(() => _saving = true);
    await widget.store.updateProfile(
      name: _nameController.text,
      bio: _bioController.text,
      skills: _skillsController.text.split(','),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(
            title: l10n.t('editProfile'),
            subtitle: l10n.t('profile'),
            onClose: () => Navigator.of(context).pop(),
          ),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.t('fullName'),
              prefixIcon: const Icon(Icons.person_rounded, size: 19),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bioController,
            maxLines: 3,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.t('bio'),
              hintText: l10n.t('bioHint'),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _skillsController,
            maxLines: 2,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l10n.t('skills'),
              hintText: l10n.t('skillsHint'),
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.auto_awesome_rounded, size: 19),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: l10n.t('saveChanges'),
            icon: Icons.check_rounded,
            expand: true,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
