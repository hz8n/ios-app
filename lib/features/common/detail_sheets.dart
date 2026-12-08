import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../requests/requests_screen.dart';

Future<void> showServiceSheet(BuildContext context, Service service) {
  final store = context.read<AppStore>();
  return showAppSheet<void>(
    context,
    child: _ServiceSheet(service: service, store: store),
  );
}

class _ServiceSheet extends StatelessWidget {
  const _ServiceSheet({required this.service, required this.store});

  final Service service;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    final tone = AppUtils.toneColor(service.colorIndex);
    final favorite = store.isServiceFavorite(service.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppUtils.toneGradient(service.colorIndex),
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: tone.withValues(alpha: 0.35),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  AppUtils.serviceIcon(service.iconKey),
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetaChip(
                      label: l10n.t('serviceDetails'),
                      color: AppColors.primaryBright,
                      dense: true,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.title(store.language),
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800, height: 1.35),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  store.toggleFavoriteService(service.id);
                  showAppSnack(
                    context,
                    favorite
                        ? l10n.t('favoritesEmpty')
                        : l10n.t('favoriteServices'),
                  );
                },
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: favorite ? AppColors.pink : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            service.description(store.language),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.7),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.schedule_rounded,
                  label: l10n.t('serviceDuration'),
                  value: service.duration(store.language),
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.payments_rounded,
                  label: l10n.t('servicePrice'),
                  value: service.price == null
                      ? l10n.t('priceOnRequest')
                      : AppUtils.price(service.price, l10n.t('sar')),
                  color: AppColors.emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l10n.t('serviceIncludes'),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...service
              .features(store.language)
              .map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.13),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: AppColors.emerald,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          feature,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(height: 1.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 20),
          Text(
            l10n.t('idealFor'),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.t('idealForBody'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                store.setPendingService(service.id);
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RequestsScreen(initialServiceId: service.id),
                  ),
                );
              },
              icon: const Icon(Icons.rocket_launch_rounded, size: 18),
              label: Text(l10n.t('requestThisService')),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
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
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

Future<void> showProjectSheet(BuildContext context, PortfolioProject project) {
  final store = context.read<AppStore>();
  final l10n = store.l10n;
  return showAppSheet<void>(
    context,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppUtils.toneGradient(project.colorIndex),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MetaChip(
                      label: project.type(store.language),
                      color: Colors.white,
                      dense: true,
                    ),
                    const Spacer(),
                    MetaChip(
                      label: '${project.year}',
                      color: Colors.white,
                      dense: true,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  project.title(store.language),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.t('projectDetails'),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            project.description(store.language),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.7),
          ),
          const SizedBox(height: 18),
          _DetailRow(
            label: l10n.t('projectServices'),
            value: project.services(store.language),
          ),
          _DetailRow(
            label: l10n.t('status'),
            value: project.completed
                ? l10n.t('projectCompleted')
                : l10n.t('projectInProgress'),
          ),
          _DetailRow(label: l10n.t('projectYear'), value: '${project.year}'),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    store.toggleFavoriteProject(project.id);
                    showAppSnack(context, l10n.t('favoriteProjects'));
                  },
                  icon: Icon(
                    store.isProjectFavorite(project.id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                  ),
                  label: Text(l10n.t('favorites')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RequestsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                  label: Text(l10n.t('homeCtaPrimary')),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showNewsSheet(BuildContext context, NewsItem item) {
  final store = context.read<AppStore>();
  final l10n = store.l10n;
  return showAppSheet<void>(
    context,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MetaChip(
                label: l10n.newsCategory(item.category),
                color: AppColors.primaryBright,
              ),
              const Spacer(),
              Text(
                l10n.date(item.date),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title(store.language),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900, height: 1.35),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              AppAvatar(name: item.author, size: 30, colorIndex: 2),
              const SizedBox(width: 8),
              Text(
                item.author,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item.body(store.language),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.8),
          ),
        ],
      ),
    ),
  );
}

Future<void> showMemberSheet(BuildContext context, TeamMember member) {
  final store = context.read<AppStore>();
  final l10n = store.l10n;
  final department = store.departments
      .where((dept) => dept.id == member.departmentId)
      .toList();
  return showAppSheet<void>(
    context,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          AppAvatar(
            name: member.name(store.language),
            size: 92,
            colorIndex: member.colorIndex,
            ring: true,
          ),
          const SizedBox(height: 14),
          Text(
            member.name(store.language),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            member.role(store.language),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            alignment: WrapAlignment.center,
            children: [
              if (department.isNotEmpty)
                MetaChip(
                  label: department.first.name(store.language),
                  icon: Icons.groups_rounded,
                  color: AppColors.primaryBright,
                ),
              MetaChip(
                label: member.isLead
                    ? l10n.t('deptLead')
                    : l10n.t('teamMembers'),
                icon: member.isLead ? Icons.star_rounded : Icons.person_rounded,
                color: member.isLead ? AppColors.amber : AppColors.cyan,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (member.skills.isNotEmpty) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.t('skills'),
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: member.skills
                  .map(
                    (skill) => MetaChip(
                      label: skill,
                      color: AppColors.textSoft,
                      icon: Icons.bolt_rounded,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
