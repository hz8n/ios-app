import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/animated_counter.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/section_header.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.tablet;

    return SingleChildScrollView(
      key: const PageStorageKey('home-scroll'),
      padding: const EdgeInsets.only(bottom: 110),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            _Hero(
              compact: compact,
              onStart: () => onNavigate(3),
              onExplore: () => onNavigate(1),
            ),
            const SizedBox(height: 26),
            _StatsStrip(compact: compact),
            const SizedBox(height: 34),
            SectionHeader(
              title: l10n.t('homeServicesTitle'),
              subtitle: l10n.t('homeServicesSubtitle'),
              onSeeAll: () => onNavigate(1),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 258,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 4),
                itemCount: store.services.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final service = store.services[index];
                  return ServiceCard(
                    service: service,
                    width: 282,
                    onTap: () => showServiceSheet(context, service),
                  );
                },
              ),
            ),
            const SizedBox(height: 34),
            SectionHeader(
              title: l10n.t('homeWorkTitle'),
              subtitle: l10n.t('homeWorkSubtitle'),
              onSeeAll: () => onNavigate(1),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 282,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 4),
                itemCount: store.portfolio.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final project = store.portfolio[index];
                  return ProjectCard(
                    project: project,
                    width: 312,
                    onTap: () => showProjectSheet(context, project),
                  );
                },
              ),
            ),
            const SizedBox(height: 36),
            _WhyUs(compact: compact),
            const SizedBox(height: 36),
            SectionHeader(
              title: l10n.t('homeTeamTitle'),
              subtitle: l10n.t('homeTeamSubtitle'),
              onSeeAll: () => onNavigate(1),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 4),
                itemCount: store.team.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final member = store.team[index];
                  return SizedBox(
                    width: 150,
                    child: MemberCard(
                      member: member,
                      onTap: () => showMemberSheet(context, member),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 34),
            _CompetitionBanner(onTap: () => onNavigate(2)),
            const SizedBox(height: 34),
            SectionHeader(
              title: l10n.t('homeNewsTitle'),
              subtitle: l10n.t('homeNewsSubtitle'),
              onSeeAll: () => onNavigate(1),
            ),
            const SizedBox(height: 12),
            ...store.news
                .take(3)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: NewsCard(
                      item: item,
                      onTap: () => showNewsSheet(context, item),
                    ),
                  ),
                ),
            const SizedBox(height: 22),
            _FinalCta(onTap: () => onNavigate(3)),
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.code_rounded,
                        size: 13,
                        color: AppColors.textFaint,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l10n.t('madeWith'),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textFaint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.t('developerCredit'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryBright.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w700,
                    ),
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

class _Hero extends StatelessWidget {
  const _Hero({
    required this.compact,
    required this.onStart,
    required this.onExplore,
  });

  final bool compact;
  final VoidCallback onStart;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.26),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _LiveDot(),
                  const SizedBox(width: 7),
                  Text(
                    l10n.t('homeBadge'),
                    style: const TextStyle(
                      color: AppColors.primaryBright,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            MetaChip(
              label: l10n.t('demoMode'),
              color: AppColors.amber,
              icon: Icons.science_rounded,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.t('homeTitle1'),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontSize: compact ? 36 : 52,
            fontWeight: FontWeight.w900,
            height: 1.2,
            letterSpacing: -1.2,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(
            Rect.fromLTWH(0, 0, bounds.width, bounds.height),
          ),
          blendMode: BlendMode.srcIn,
          child: Text(
            l10n.t('homeTitle2'),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: compact ? 36 : 52,
              fontWeight: FontWeight.w900,
              height: 1.15,
              letterSpacing: -1.2,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            l10n.t('homeSubtitle'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              height: 1.75,
              fontSize: compact ? 13 : 14.5,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            GradientButton(
              label: l10n.t('homeCtaPrimary'),
              icon: Icons.rocket_launch_rounded,
              onPressed: onStart,
            ),
            OutlinedButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(l10n.t('homeCtaSecondary')),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 54),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            AvatarStack(
              names: store.team
                  .take(4)
                  .map((m) => m.name(store.language))
                  .toList(),
              size: 30,
              colors: store.team.take(4).map((m) => m.colorIndex).toList(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('trustedBy'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < 5; i++)
                        const Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: AppColors.amber,
                        ),
                      const SizedBox(width: 4),
                      Text(
                        '4.9',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textFaint,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: 24),
          const _HeroVisual(height: 230),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 6, child: text),
        const SizedBox(width: 36),
        const Expanded(flex: 4, child: _HeroVisual(height: 400)),
      ],
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_controller),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.emerald,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/hero.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF2A1650),
                            Color(0xFF0D1B33),
                            Color(0xFF160F2A),
                          ],
                        ),
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.08),
                          AppColors.background.withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    top: 18,
                    child: Row(
                      children: [
                        MetaChip(
                          label: 'DESIGN × CODE',
                          color: Colors.white,
                          icon: Icons.bolt_rounded,
                          dense: true,
                        ),
                        const Spacer(),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.3),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('appTagline'),
                          maxLines: 2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _MiniStat(
                              value:
                                  '${context.watch<AppStore>().services.length}+',
                              label: l10n.t('services'),
                            ),
                            const SizedBox(width: 10),
                            _MiniStat(
                              value:
                                  '${context.watch<AppStore>().team.length}+',
                              label: l10n.t('teamMembers'),
                            ),
                            const Spacer(),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.arrow_outward_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: -10,
            top: 60,
            child: _FloatingChip(
              icon: Icons.code_rounded,
              label: 'Flutter',
              color: AppColors.cyan,
              compact: height < 300,
            ),
          ),
          Positioned(
            right: -6,
            top: height * 0.4,
            child: _FloatingChip(
              icon: Icons.palette_rounded,
              label: 'UI / UX',
              color: AppColors.pink,
              compact: height < 300,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 8.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
    required this.color,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardRaised.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final stats = [
      (
        store.services.length,
        '+',
        l10n.t('statServices'),
        Icons.design_services_rounded,
        AppColors.primaryBright,
      ),
      (
        store.portfolio.length + 42,
        '+',
        l10n.t('statProjects'),
        Icons.rocket_launch_rounded,
        AppColors.cyan,
      ),
      (
        store.team.length,
        '',
        l10n.t('statTeam'),
        Icons.groups_rounded,
        AppColors.pink,
      ),
      (6, '+', l10n.t('statYears'), Icons.verified_rounded, AppColors.emerald),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 850 ? 4 : 2;
        final itemWidth = (width - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: stats.map((stat) {
            return SizedBox(
              width: itemWidth,
              child: GlassCard(
                padding: EdgeInsets.all(compact ? 14 : 16),
                radius: 20,
                child: Row(
                  children: [
                    Container(
                      width: compact ? 36 : 42,
                      height: compact ? 36 : 42,
                      decoration: BoxDecoration(
                        color: stat.$5.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        stat.$4,
                        size: compact ? 18 : 21,
                        color: stat.$5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedCounter(
                            value: stat.$1,
                            suffix: stat.$2,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: compact ? 18 : 21,
                                ),
                          ),
                          Text(
                            stat.$3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: compact ? 9 : 10.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _WhyUs extends StatelessWidget {
  const _WhyUs({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    final items = [
      (
        Icons.groups_rounded,
        l10n.t('why1Title'),
        l10n.t('why1Body'),
        AppColors.primaryBright,
      ),
      (
        Icons.verified_rounded,
        l10n.t('why2Title'),
        l10n.t('why2Body'),
        AppColors.cyan,
      ),
      (
        Icons.security_rounded,
        l10n.t('why3Title'),
        l10n.t('why3Body'),
        AppColors.emerald,
      ),
    ];

    return GlassCard(
      padding: EdgeInsets.all(compact ? 18 : 24),
      radius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('whyUs'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 680 ? 3 : 1;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: items.map((item) {
                  return SizedBox(
                    width: itemWidth,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: item.$4.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: item.$4.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(item.$1, color: item.$4, size: 23),
                          const SizedBox(height: 9),
                          Text(
                            item.$2,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CompetitionBanner extends StatelessWidget {
  const _CompetitionBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final first = store.officialQuizzes.first;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF3B1A6B), Color(0xFF16102A), Color(0xFF0B1F33)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              MetaChip(
                label: l10n.t('compOfficialTab'),
                color: AppColors.amber,
                icon: Icons.emoji_events_rounded,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.t('homeCompTitle'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 19 : 23,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n.t('homeCompSubtitle'),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted, height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  MetaChip(
                    label:
                        '${first.questions.length} ${l10n.t('questionsCount')}',
                    icon: Icons.quiz_rounded,
                    color: AppColors.cyan,
                    dense: true,
                  ),
                  MetaChip(
                    label:
                        '${l10n.t('prizeLabel')} ${first.prizePercent.toInt()}%',
                    icon: Icons.card_giftcard_rounded,
                    color: AppColors.emerald,
                    dense: true,
                  ),
                ],
              ),
            ],
          );

          return compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: 14),
                    GradientButton(
                      label: l10n.t('homeCompCta'),
                      icon: Icons.sports_esports_rounded,
                      expand: true,
                      onPressed: onTap,
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 16),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    GradientButton(
                      label: l10n.t('homeCompCta'),
                      onPressed: onTap,
                    ),
                  ],
                );
        },
      ),
    );
  }
}

class _FinalCta extends StatelessWidget {
  const _FinalCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 540;
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.t('homeCtaTitle'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.t('homeCtaTitle2'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 28 : 34,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n.t('homeCtaSubtitle'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          );
          final button = FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDeep,
              minimumSize: const Size(0, 50),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(l10n.t('homeCtaButton')),
          );
          return compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    content,
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, child: button),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: content),
                    const SizedBox(width: 18),
                    button,
                  ],
                );
        },
      ),
    );
  }
}
