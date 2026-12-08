import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';

/// Full-app search across services, work, people, news and FAQs.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';
  int _filter = 0;

  static const _filters = <({IconData icon, String key})>[
    (icon: Icons.apps_rounded, key: 'filterAll'),
    (icon: Icons.design_services_rounded, key: 'searchServices'),
    (icon: Icons.work_rounded, key: 'searchProjects'),
    (icon: Icons.groups_rounded, key: 'searchTeam'),
    (icon: Icons.newspaper_rounded, key: 'searchNews'),
    (icon: Icons.help_outline_rounded, key: 'searchFaq'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _matches(List<String> fields, String query) {
    if (query.isEmpty) return true;
    return fields.any((field) => field.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final query = _query.trim().toLowerCase();
    final searching = query.isNotEmpty || _filter != 0;
    final groups = searching
        ? _buildGroups(context, store, query)
        : <_SearchGroup>[];
    final total = groups.fold<int>(0, (sum, group) => sum + group.count);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ContentWidth(
            child: Column(
              children: [
                PageHeader(
                  title: l10n.t('searchTitle'),
                  subtitle: l10n.t('searchHint'),
                  onBack: () => Navigator.of(context).pop(),
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                  actions: [
                    if (_query.isNotEmpty)
                      RoundAction(
                        icon: Icons.close_rounded,
                        onTap: () {
                          _controller.clear();
                          setState(() => _query = '');
                          _focusNode.requestFocus();
                        },
                        tooltip: l10n.t('searchClear'),
                      ),
                  ],
                ),
                _SearchField(
                  controller: _controller,
                  focusNode: _focusNode,
                  hint: l10n.t('searchHint'),
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () {
                    _controller.clear();
                    setState(() => _query = '');
                    _focusNode.requestFocus();
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final item = _filters[index];
                      return _FilterPill(
                        icon: item.icon,
                        label: l10n.t(item.key),
                        selected: _filter == index,
                        onTap: () => setState(() => _filter = index),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: !searching
                        ? _SearchLanding(
                            key: const ValueKey('landing'),
                            onSuggestion: (value) {
                              _controller.text = value;
                              _controller.selection = TextSelection.collapsed(
                                offset: value.length,
                              );
                              setState(() => _query = value);
                            },
                          )
                        : total == 0
                        ? EmptyState(
                            key: const ValueKey('empty'),
                            icon: Icons.search_off_rounded,
                            title: l10n.t('searchNoResults'),
                            body: l10n.t('searchNoResultsBody'),
                            actionLabel: l10n.t('searchClear'),
                            onAction: () {
                              _controller.clear();
                              setState(() {
                                _query = '';
                                _filter = 0;
                              });
                              _focusNode.requestFocus();
                            },
                          )
                        : ListView(
                            key: const ValueKey('results'),
                            padding: const EdgeInsets.only(bottom: 28),
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${l10n.t('searchResultsFor')} '
                                      '“${_query.trim()}”',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.textMuted,
                                          ),
                                    ),
                                  ),
                                  MetaChip(
                                    label: '$total ${l10n.t('resultsCount')}',
                                    color: AppColors.primaryBright,
                                    dense: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...groups,
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_SearchGroup> _buildGroups(
    BuildContext context,
    AppStore store,
    String query,
  ) {
    final l10n = store.l10n;
    final language = store.language;
    final groups = <_SearchGroup>[];

    if (_filter == 0 || _filter == 1) {
      final matches = store.services.where((service) {
        return _matches([
          service.titleAr,
          service.titleEn,
          service.descriptionAr,
          service.descriptionEn,
          ...service.featuresAr,
          ...service.featuresEn,
          service.durationAr,
          service.durationEn,
        ], query);
      }).toList();
      if (matches.isNotEmpty) {
        groups.add(
          _SearchGroup(
            title: l10n.t('searchServices'),
            icon: Icons.design_services_rounded,
            color: AppColors.primaryBright,
            items: [
              for (final service in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ServiceCard(
                    service: service,
                    onTap: () => showServiceSheet(context, service),
                  ),
                ),
            ],
          ),
        );
      }
    }

    if (_filter == 0 || _filter == 2) {
      final matches = store.portfolio.where((project) {
        return _matches([
          project.titleAr,
          project.titleEn,
          project.descriptionAr,
          project.descriptionEn,
          project.typeAr,
          project.typeEn,
          project.servicesAr,
          project.servicesEn,
        ], query);
      }).toList();
      if (matches.isNotEmpty) {
        groups.add(
          _SearchGroup(
            title: l10n.t('searchProjects'),
            icon: Icons.work_rounded,
            color: AppColors.cyan,
            items: [
              for (final project in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProjectCard(
                    project: project,
                    onTap: () => showProjectSheet(context, project),
                  ),
                ),
            ],
          ),
        );
      }
    }

    if (_filter == 0 || _filter == 3) {
      final matches = store.team.where((member) {
        return _matches([
          member.nameAr,
          member.nameEn,
          member.roleAr,
          member.roleEn,
          ...member.skills,
        ], query);
      }).toList();
      if (matches.isNotEmpty) {
        groups.add(
          _SearchGroup(
            title: l10n.t('searchTeam'),
            icon: Icons.groups_rounded,
            color: AppColors.pink,
            items: [
              for (final member in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _MemberResultTile(member: member),
                ),
            ],
          ),
        );
      }
    }

    if (_filter == 0 || _filter == 4) {
      final matches = store.news.where((item) {
        return _matches([
          item.titleAr,
          item.titleEn,
          item.bodyAr,
          item.bodyEn,
          l10n.newsCategory(item.category),
        ], query);
      }).toList();
      if (matches.isNotEmpty) {
        groups.add(
          _SearchGroup(
            title: l10n.t('searchNews'),
            icon: Icons.newspaper_rounded,
            color: AppColors.amber,
            items: [
              for (final item in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: NewsCard(
                    item: item,
                    onTap: () => showNewsSheet(context, item),
                  ),
                ),
            ],
          ),
        );
      }
    }

    if (_filter == 0 || _filter == 5) {
      final matches = store.faqs.where((faq) {
        return _matches([
          faq.questionAr,
          faq.questionEn,
          faq.answerAr,
          faq.answerEn,
        ], query);
      }).toList();
      if (matches.isNotEmpty) {
        groups.add(
          _SearchGroup(
            title: l10n.t('searchFaq'),
            icon: Icons.help_outline_rounded,
            color: AppColors.blue,
            items: [
              for (final faq in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _FaqResultTile(faq: faq, language: language),
                ),
            ],
          ),
        );
      }
    }

    return groups;
  }
}

class _SearchGroup extends StatelessWidget {
  const _SearchGroup({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> items;

  int get count => items.length;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 6),
              MetaChip(label: '$count', color: color, dense: true),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 9),
          ...items,
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.045)
            : Colors.white,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.primaryBright,
          size: 21,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.cancel_rounded, size: 18),
              color: AppColors.textFaint,
            );
          },
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.45),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryBright : AppColors.textMuted;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchLanding extends StatelessWidget {
  const _SearchLanding({super.key, required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final language = store.language;
    final suggestions = <String>[
      ...store.services.take(2).map((item) => item.title(language)),
      ...store.portfolio.take(2).map((item) => item.title(language)),
      ...store.team.take(2).map((item) => item.name(language)),
      ...store.news.take(1).map((item) => item.title(language)),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const SizedBox(height: 26),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.24),
                  AppColors.cyan.withValues(alpha: 0.08),
                ],
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.28),
              ),
            ),
            child: const Icon(
              Icons.travel_explore_rounded,
              size: 38,
              color: AppColors.primaryBright,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.t('searchEmptyTitle'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.t('searchEmptyBody'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 26),
        Text(
          l10n.t('searchSuggestions'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in suggestions)
              ActionChip(
                avatar: const Icon(
                  Icons.north_west_rounded,
                  size: 14,
                  color: AppColors.primaryBright,
                ),
                label: Text(suggestion),
                onPressed: () => onSuggestion(suggestion),
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                side: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.22),
                ),
                labelStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          l10n.t('searchBrowse'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        _BrowseTile(
          icon: Icons.design_services_rounded,
          color: AppColors.primaryBright,
          title: l10n.t('searchServices'),
          subtitle: '${store.services.length} ${l10n.t('services')}',
          onTap: () => onSuggestion(store.services.first.title(language)),
        ),
        const SizedBox(height: 8),
        _BrowseTile(
          icon: Icons.work_rounded,
          color: AppColors.cyan,
          title: l10n.t('searchProjects'),
          subtitle: '${store.portfolio.length} ${l10n.t('projects')}',
          onTap: () => onSuggestion(store.portfolio.first.title(language)),
        ),
        const SizedBox(height: 8),
        _BrowseTile(
          icon: Icons.groups_rounded,
          color: AppColors.pink,
          title: l10n.t('searchTeam'),
          subtitle: '${store.team.length} ${l10n.t('members')}',
          onTap: () => onSuggestion(store.team.first.name(language)),
        ),
      ],
    );
  }
}

class _BrowseTile extends StatelessWidget {
  const _BrowseTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      radius: 16,
      onTap: onTap,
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
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textFaint, fontSize: 9.5),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_left_rounded,
            size: 18,
            color: AppColors.textFaint,
          ),
        ],
      ),
    );
  }
}

class _MemberResultTile extends StatelessWidget {
  const _MemberResultTile({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      radius: 17,
      onTap: () => showMemberSheet(context, member),
      child: Row(
        children: [
          AppAvatar(
            name: member.name(store.language),
            size: 46,
            colorIndex: member.colorIndex,
            ring: member.isLead,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name(store.language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (member.isLead) ...[
                      const SizedBox(width: 6),
                      MetaChip(
                        label: l10n.t('deptLead'),
                        color: AppColors.amber,
                        dense: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  member.role(store.language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    for (final skill in member.skills.take(3))
                      MetaChip(
                        label: skill,
                        color: AppColors.primaryBright,
                        dense: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_left_rounded,
            size: 18,
            color: AppColors.textFaint,
          ),
        ],
      ),
    );
  }
}

class _FaqResultTile extends StatelessWidget {
  const _FaqResultTile({required this.faq, required this.language});

  final FaqItem faq;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 17,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          iconColor: AppColors.primaryBright,
          collapsedIconColor: AppColors.textFaint,
          leading: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.question_answer_rounded,
              size: 16,
              color: AppColors.blue,
            ),
          ),
          title: Text(
            faq.question(language),
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                faq.answer(language),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(height: 1.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
