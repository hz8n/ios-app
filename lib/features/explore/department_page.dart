import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/section_header.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';

class DepartmentPage extends StatelessWidget {
  const DepartmentPage({super.key, required this.departmentId});

  final String departmentId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final matches = store.departments.where((d) => d.id == departmentId);
    final department = matches.isEmpty
        ? store.departments.first
        : matches.first;
    final members = store.team
        .where((member) => member.departmentId == department.id)
        .toList();
    final lead = members.where((member) => member.isLead).toList();
    final services = store.services
        .where((service) => service.departmentId == department.id)
        .toList();
    final projects = store.portfolio
        .where((project) => project.departmentId == department.id)
        .toList();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.t('deptExplore'),
                    onBack: () => Navigator.of(context).pop(),
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 14),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppUtils.toneGradient(department.colorIndex),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppUtils.toneColor(department.colorIndex)
                              .withValues(alpha: 0.3),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                AppUtils.departmentIcon(department.iconKey),
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                            const Spacer(),
                            MetaChip(
                              label: '${members.length} ${l10n.t('members')}',
                              color: Colors.white,
                              icon: Icons.groups_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          department.name(store.language),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          department.description(store.language),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 13,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (lead.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          AppAvatar(
                            name: lead.first.name(store.language),
                            size: 50,
                            colorIndex: lead.first.colorIndex,
                            ring: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MetaChip(
                                  label: l10n.t('deptLead'),
                                  color: AppColors.amber,
                                  icon: Icons.star_rounded,
                                  dense: true,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  lead.first.name(store.language),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  lead.first.role(store.language),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                showMemberSheet(context, lead.first),
                            icon: const Icon(Icons.arrow_forward_rounded),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  SectionHeader(title: l10n.t('teamMembers')),
                  const SizedBox(height: 12),
                  _Grid(
                    minWidth: 140,
                    children: members
                        .map(
                          (member) => MemberCard(
                            member: member,
                            onTap: () => showMemberSheet(context, member),
                          ),
                        )
                        .toList(),
                  ),
                  if (services.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    SectionHeader(title: l10n.t('servicesTitle')),
                    const SizedBox(height: 12),
                    _Grid(
                      children: services
                          .map(
                            (service) => ServiceCard(
                              service: service,
                              onTap: () => showServiceSheet(context, service),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  if (projects.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    SectionHeader(title: l10n.t('portfolioTitle')),
                    const SizedBox(height: 12),
                    _Grid(
                      children: projects
                          .map(
                            (project) => ProjectCard(
                              project: project,
                              onTap: () => showProjectSheet(context, project),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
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
