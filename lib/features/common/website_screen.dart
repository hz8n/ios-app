import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

/// Official website hub: preview, quick stats, social links and safe launch.
class WebsiteScreen extends StatelessWidget {
  const WebsiteScreen({super.key});

  Future<void> _open(BuildContext context, {String? url}) async {
    final store = context.read<AppStore>();
    final target = url ?? store.websiteUrl;
    final opened = await AppUtils.openUrl(target);
    if (!context.mounted || opened) return;
    showAppSnack(context, store.l10n.t('websiteOpenFailed'), error: true);
  }

  Future<void> _copy(BuildContext context, String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    showAppSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ContentWidth(
            child: Column(
              children: [
                PageHeader(
                  title: l10n.t('websiteTitle'),
                  subtitle: l10n.t('websiteSubtitle'),
                  onBack: () => Navigator.of(context).pop(),
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                  actions: [
                    RoundAction(
                      icon: Icons.copy_rounded,
                      onTap: () => _copy(
                        context,
                        store.websiteUrl,
                        l10n.t('websiteCopied'),
                      ),
                      tooltip: l10n.t('copy'),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 30),
                    children: [
                      _BrowserPreview(
                        onVisit: () => _open(context),
                        onCopy: () => _copy(
                          context,
                          store.websiteUrl,
                          l10n.t('websiteCopied'),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _StatsStrip(store: store),
                      const SizedBox(height: 18),
                      _SectionTitle(
                        icon: Icons.link_rounded,
                        title: l10n.t('websiteUrl'),
                        color: AppColors.emerald,
                      ),
                      const SizedBox(height: 9),
                      GlassCard(
                        padding: const EdgeInsets.all(14),
                        radius: 18,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.emerald.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.lock_rounded,
                                size: 19,
                                color: AppColors.emerald,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    store.websiteUrl
                                        .replaceFirst('https://', '')
                                        .replaceFirst('/', ''),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.t('websiteSecure'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.emerald,
                                          fontSize: 9.5,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _open(context),
                              icon: const Icon(
                                Icons.open_in_new_rounded,
                                size: 19,
                              ),
                              color: AppColors.emerald,
                              tooltip: l10n.t('openInBrowser'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _SectionTitle(
                        icon: Icons.auto_graph_rounded,
                        title: l10n.t('websiteHighlights'),
                        color: AppColors.primaryBright,
                      ),
                      const SizedBox(height: 9),
                      GlassCard(
                        padding: const EdgeInsets.all(15),
                        radius: 18,
                        child: Column(
                          children: [
                            _HighlightRow(
                              icon: Icons.design_services_rounded,
                              color: AppColors.primaryBright,
                              title: l10n.t('servicesTitle'),
                              value:
                                  '${store.services.length} ${l10n.t('services')}',
                            ),
                            const Divider(height: 20),
                            _HighlightRow(
                              icon: Icons.work_rounded,
                              color: AppColors.cyan,
                              title: l10n.t('portfolioTitle'),
                              value:
                                  '${store.portfolio.length} ${l10n.t('projects')}',
                            ),
                            const Divider(height: 20),
                            _HighlightRow(
                              icon: Icons.groups_rounded,
                              color: AppColors.pink,
                              title: l10n.t('teamTitle'),
                              value:
                                  '${store.team.length} ${l10n.t('members')}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _SectionTitle(
                        icon: Icons.alternate_email_rounded,
                        title: l10n.t('followUs'),
                        color: AppColors.pink,
                      ),
                      const SizedBox(height: 9),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 620 ? 3 : 2;
                          final width =
                              (constraints.maxWidth - (columns - 1) * 9) /
                              columns;
                          return Wrap(
                            spacing: 9,
                            runSpacing: 9,
                            children: [
                              for (final social in store.socials)
                                SizedBox(
                                  width: width,
                                  child: _SocialTile(
                                    social: social,
                                    onTap: () =>
                                        _open(context, url: social.url),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.amber.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                l10n.t('websiteNote'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrowserPreview extends StatelessWidget {
  const _BrowserPreview({required this.onVisit, required this.onCopy});

  final VoidCallback onVisit;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 40,
            spreadRadius: -8,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
              color: Colors.white.withValues(alpha: 0.035),
              child: Row(
                children: [
                  for (final color in const [
                    AppColors.rose,
                    AppColors.amber,
                    AppColors.emerald,
                  ])
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            size: 10,
                            color: AppColors.emerald,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              store.websiteUrl
                                  .replaceFirst('https://', '')
                                  .replaceFirst('/', ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.refresh_rounded,
                    size: 13,
                    color: AppColors.textFaint,
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2A1650),
                    Color(0xFF140F22),
                    Color(0xFF0C1D27),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppLogo(size: 36),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ROBOT IT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              l10n.t('websiteHeroTagline'),
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MetaChip(
                        label: l10n.t('websiteSecure'),
                        icon: Icons.verified_rounded,
                        color: AppColors.emerald,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    l10n.t('websitePreviewTitle'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    l10n.t('websitePreviewBody'),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.65,
                      color: AppColors.textSoft,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onVisit,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(Icons.language_rounded, size: 17),
                          label: Text(l10n.t('websiteOpen')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: onCopy,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(l10n.t('copy')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
      (store.services.length, l10n.t('services'), AppColors.primaryBright),
      (store.portfolio.length + 42, l10n.t('projects'), AppColors.cyan),
      (store.team.length, l10n.t('teamMembers'), AppColors.pink),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 16) / 3;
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
                    vertical: 13,
                  ),
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedCounter(
                        value: stat.$1,
                        suffix: '+',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: stat.$3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        stat.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 9.5,
                        ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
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
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({required this.social, required this.onTap});

  final SocialLink social;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    final color = switch (social.platform) {
      'instagram' => AppColors.pink,
      'x' => AppColors.textSoft,
      'tiktok' => AppColors.cyan,
      'linkedin' => AppColors.blue,
      'youtube' => AppColors.rose,
      'snapchat' => AppColors.amber,
      'facebook' => AppColors.blue,
      _ => AppColors.emerald,
    };
    return GlassCard(
      padding: const EdgeInsets.all(11),
      radius: 15,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              AppUtils.socialIcon(social.platform),
              size: 17,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.social(social.platform),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontWeight: FontWeight.w800, fontSize: 10.5),
                ),
                Text(
                  social.handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textFaint, fontSize: 8.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
