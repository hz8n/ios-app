import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';
import '../common/search_screen.dart';
import 'department_page.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final filters = [
      l10n.t('filterAll'),
      l10n.t('filterAbout'),
      l10n.t('filterServices'),
      l10n.t('filterWork'),
      l10n.t('filterTeam'),
      l10n.t('filterNews'),
      l10n.t('filterFaq'),
    ];

    return SingleChildScrollView(
      key: const PageStorageKey('explore-scroll'),
      padding: const EdgeInsets.only(bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  l10n.t('exploreTitle'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.t('exploreSubtitle'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh
                          .withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.t('searchPlaceholder'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.t('navSearch'),
                            style: const TextStyle(
                              color: AppColors.primaryBright,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final selected = _filter == index;
                return ChoiceChip(
                  label: Text(filters[index]),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = index),
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primaryBright
                        : AppColors.textMuted,
                  ),
                  selectedColor: AppColors.primary.withValues(alpha: 0.16),
                  backgroundColor: Colors.white.withValues(alpha: 0.035),
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.07),
                  ),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Column(
                key: ValueKey(_filter),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _sections(context, store),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    final all = _filter == 0;
    final sections = <Widget>[];

    if (all || _filter == 1) {
      sections.add(_AboutBlock(store: store));
      sections.add(const SizedBox(height: 28));
      sections.add(
        SectionHeader(
          title: l10n.t('departmentsTitle'),
          subtitle: l10n.t('departmentsSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        _Grid(
          children: store.departments
              .map(
                (dept) => DepartmentCard(
                  department: dept,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DepartmentPage(departmentId: dept.id),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
      sections.add(const SizedBox(height: 20));
      sections.add(_VisionMission(store: store));
      sections.add(const SizedBox(height: 20));
      sections.add(_ValuesRow(store: store));
      if (all) sections.add(const SizedBox(height: 32));
    }

    if (all || _filter == 2) {
      sections.add(
        SectionHeader(
          title: l10n.t('servicesTitle'),
          subtitle: l10n.t('servicesSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        _Grid(
          children: store.services
              .map(
                (service) => ServiceCard(
                  service: service,
                  onTap: () => showServiceSheet(context, service),
                ),
              )
              .toList(),
        ),
      );
      if (all) sections.add(const SizedBox(height: 32));
    }

    if (all || _filter == 3) {
      sections.add(
        SectionHeader(
          title: l10n.t('portfolioTitle'),
          subtitle: l10n.t('portfolioSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        _Grid(
          children: store.portfolio
              .map(
                (project) => ProjectCard(
                  project: project,
                  onTap: () => showProjectSheet(context, project),
                ),
              )
              .toList(),
        ),
      );
      if (all) sections.add(const SizedBox(height: 32));
    }

    if (all || _filter == 4) {
      sections.add(
        SectionHeader(
          title: l10n.t('teamTitle'),
          subtitle: l10n.t('teamSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        _Grid(
          minWidth: 140,
          children: store.team
              .map(
                (member) => MemberCard(
                  member: member,
                  onTap: () => showMemberSheet(context, member),
                ),
              )
              .toList(),
        ),
      );
      if (all) sections.add(const SizedBox(height: 32));
    }

    if (all || _filter == 5) {
      sections.add(
        SectionHeader(
          title: l10n.t('newsTitle'),
          subtitle: l10n.t('newsSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        Column(
          children: store.news
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: NewsCard(
                    item: item,
                    onTap: () => showNewsSheet(context, item),
                  ),
                ),
              )
              .toList(),
        ),
      );
      if (all) sections.add(const SizedBox(height: 32));
    }

    if (all || _filter == 6) {
      sections.add(
        SectionHeader(
          title: l10n.t('faqTitle'),
          subtitle: l10n.t('faqSubtitle'),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(
        Column(
          children: store.faqs
              .map(
                (faq) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _FaqTile(faq: faq),
                ),
              )
              .toList(),
        ),
      );
      sections.add(const SizedBox(height: 12));
      sections.add(_FaqContact(onTap: () => widget.onNavigate(3)));
    }

    return sections;
  }
}

class _AboutBlock extends StatelessWidget {
  const _AboutBlock({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(22),
      radius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetaChip(
            label: l10n.t('aboutBadge'),
            color: AppColors.primaryBright,
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.t('aboutTitle'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.35,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.t('aboutBody'),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted, height: 1.75),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              AppAvatar(name: 'Al3rab', size: 40, colorIndex: 0, ring: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Al3rab',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      l10n.t('developerRole'),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              MetaChip(
                label: l10n.t('developerCredit'),
                color: AppColors.cyan,
                dense: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DepartmentCard extends StatelessWidget {
  const DepartmentCard({
    super.key,
    required this.department,
    required this.onTap,
  });

  final Department department;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final tone = AppUtils.toneColor(department.colorIndex);
    final members = store.team
        .where((member) => member.departmentId == department.id)
        .toList();

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppUtils.toneGradient(department.colorIndex),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: tone.withValues(alpha: 0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  AppUtils.departmentIcon(department.iconKey),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const Spacer(),
              AvatarStack(
                names: members
                    .take(3)
                    .map((member) => member.name(store.language))
                    .toList(),
                colors: members.take(3).map((m) => m.colorIndex).toList(),
                size: 28,
                max: 3,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            department.name(store.language),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            department.description(store.language),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              MetaChip(
                label:
                    '${l10n.t('deptLead')}: ${department.lead(store.language)}',
                icon: Icons.star_rounded,
                color: AppColors.amber,
                dense: true,
              ),
              const SizedBox(width: 6),
              MetaChip(
                label: '${members.length} ${l10n.t('members')}',
                icon: Icons.groups_rounded,
                color: tone,
                dense: true,
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.primaryBright,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisionMission extends StatelessWidget {
  const _VisionMission({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    final cards = [
      (
        Icons.visibility_rounded,
        l10n.t('visionTitle'),
        l10n.t('visionBody'),
        AppColors.cyan,
      ),
      (
        Icons.flag_rounded,
        l10n.t('missionTitle'),
        l10n.t('missionBody'),
        AppColors.primaryBright,
      ),
    ];
    return _Grid(
      minWidth: 280,
      children: cards.map((card) {
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                card.$4.withValues(alpha: 0.14),
                card.$4.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: card.$4.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(card.$1, color: card.$4, size: 26),
              const SizedBox(height: 10),
              Text(
                card.$2,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                card.$3,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.6, color: AppColors.textMuted),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ValuesRow extends StatelessWidget {
  const _ValuesRow({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    final values = [
      (Icons.diamond_rounded, l10n.t('valueCraft'), AppColors.primaryBright),
      (Icons.lightbulb_rounded, l10n.t('valueInnovation'), AppColors.amber),
      (Icons.visibility_rounded, l10n.t('valueClarity'), AppColors.cyan),
      (Icons.handshake_rounded, l10n.t('valueCommitment'), AppColors.emerald),
      (Icons.groups_rounded, l10n.t('valueTeamwork'), AppColors.pink),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('valuesTitle'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: values
              .map(
                (value) =>
                    MetaChip(label: value.$2, icon: value.$1, color: value.$3),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.faq});

  final FaqItem faq;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 18,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      size: 18,
                      color: AppColors.primaryBright,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      widget.faq.question(store.language),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700, height: 1.4),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Text(
                widget.faq.answer(store.language),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.7, color: AppColors.textMuted),
              ),
            ),
            crossFadeState: _open
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _FaqContact extends StatelessWidget {
  const _FaqContact({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.16),
            AppColors.cyan.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.support_agent_rounded,
            size: 32,
            color: AppColors.primaryBright,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.t('faqContactTitle'),
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  l10n.t('faqContactBody'),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          FilledButton.tonal(
            onPressed: onTap,
            child: Text(l10n.t('contactUs')),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children, this.minWidth = 250});

  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = (width / (minWidth + 10)).floor().clamp(1, 4);
        final itemWidth = (width - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}
