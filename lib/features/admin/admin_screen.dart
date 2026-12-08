import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../data/demo_data.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import '../common/detail_sheets.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final sections = [
      l10n.t('adminOverview'),
      l10n.t('adminRequests'),
      l10n.t('adminServices'),
      l10n.t('adminPortfolio'),
      l10n.t('adminNews'),
      l10n.t('adminUsers'),
      l10n.t('adminCoupons'),
      l10n.t('adminReviews'),
    ];

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: store.isAdmin
              ? Column(
                  children: [
                    ContentWidth(
                      maxWidth: 1100,
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                      child: Row(
                        children: [
                          RoundAction(
                            icon:
                                Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.t('adminTitle'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.4,
                                      ),
                                ),
                                Text(
                                  l10n.t('adminSubtitle'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          RoleBadge(
                            role: store.role,
                            label: l10n.role(store.role),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: sections.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final selected = _section == index;
                          return ChoiceChip(
                            label: Text(sections[index]),
                            selected: selected,
                            onSelected: (_) => setState(() => _section = index),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected
                                  ? AppColors.primaryBright
                                  : AppColors.textMuted,
                            ),
                            selectedColor: AppColors.primary.withValues(
                              alpha: 0.16,
                            ),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.03,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary.withValues(alpha: 0.4)
                                  : Colors.white.withValues(alpha: 0.06),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 28),
                        child: ContentWidth(
                          maxWidth: 1100,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: switch (_section) {
                              0 => _Overview(
                                key: const ValueKey('overview'),
                                onSection: (value) =>
                                    setState(() => _section = value),
                              ),
                              1 => const _ManageRequests(
                                key: ValueKey('requests'),
                              ),
                              2 => const _ManageServices(
                                key: ValueKey('services'),
                              ),
                              3 => const _ManagePortfolio(
                                key: ValueKey('portfolio'),
                              ),
                              4 => const _ManageNews(key: ValueKey('news')),
                              5 => const _ManageUsers(key: ValueKey('users')),
                              6 => const _ManageCoupons(
                                key: ValueKey('coupons'),
                              ),
                              _ => const _ManageReviews(
                                key: ValueKey('reviews'),
                              ),
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: ContentWidth(
                    child: GlassCard(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.pink.withValues(alpha: 0.12),
                              border: Border.all(
                                color: AppColors.pink.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 36,
                              color: AppColors.pink,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('adminGateTitle'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.t('adminGateBody'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.6,
                                ),
                          ),
                          const SizedBox(height: 18),
                          GradientButton(
                            label: l10n.t('unlockAdmin'),
                            icon: Icons.key_rounded,
                            expand: true,
                            onPressed: () async {
                              await store.setRole(UserRole.admin);
                              if (!context.mounted) return;
                              showAppSnack(context, l10n.role(UserRole.admin));
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({super.key, required this.onSection});

  final ValueChanged<int> onSection;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 850 ? 4 : 2;
            final itemWidth = (width - (columns - 1) * 8) / columns;
            final items = [
              (
                Icons.receipt_long_rounded,
                '${store.newRequestsCount}',
                l10n.t('kpiNewRequests'),
                AppColors.amber,
                1,
              ),
              (
                Icons.people_rounded,
                '${store.clientsCount}',
                l10n.t('kpiClients'),
                AppColors.cyan,
                5,
              ),
              (
                Icons.rocket_launch_rounded,
                '${store.activeProjectsCount}',
                l10n.t('kpiActiveProjects'),
                AppColors.primaryBright,
                0,
              ),
              (
                Icons.star_rounded,
                store.averageRating.toStringAsFixed(1),
                l10n.t('kpiRating'),
                AppColors.emerald,
                7,
              ),
            ];
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items
                  .map(
                    (item) => SizedBox(
                      width: itemWidth,
                      child: GlassCard(
                        padding: const EdgeInsets.all(13),
                        radius: 18,
                        onTap: () => onSection(item.$5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(item.$1, color: item.$4, size: 21),
                            const SizedBox(height: 9),
                            Text(
                              item.$2,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 23,
                                  ),
                            ),
                            Text(
                              item.$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 9,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.t('weeklyRequests'),
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  MetaChip(
                    label: l10n.t('weeklyChartHint'),
                    color: AppColors.textMuted,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 120,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final values = store.weeklyRequests;
                    final max = values.reduce((a, b) => a > b ? a : b);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(values.length, (index) {
                        final value = values[index];
                        final height = max == 0 ? 8.0 : 16 + (value / max) * 84;
                        final date = DateTime.now().subtract(
                          Duration(days: values.length - 1 - index),
                        );
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '$value',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryBright,
                                ),
                              ),
                              const SizedBox(height: 3),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                height: height,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _weekday(date.weekday, store.language),
                                style: TextStyle(
                                  fontSize: 8,
                                  color: AppColors.textFaint,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.t('quickActions'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _QuickAction(
              icon: Icons.receipt_long_rounded,
              label: l10n.t('manageRequests'),
              color: AppColors.amber,
              onTap: () => onSection(1),
            ),
            _QuickAction(
              icon: Icons.design_services_rounded,
              label: l10n.t('manageServices'),
              color: AppColors.primaryBright,
              onTap: () => onSection(2),
            ),
            _QuickAction(
              icon: Icons.newspaper_rounded,
              label: l10n.t('manageNews'),
              color: AppColors.cyan,
              onTap: () => onSection(4),
            ),
            _QuickAction(
              icon: Icons.people_rounded,
              label: l10n.t('manageUsers'),
              color: AppColors.pink,
              onTap: () => onSection(5),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.t('latestActivity'),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        ...store.logs
            .take(5)
            .map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: GlassCard(
                  padding: const EdgeInsets.all(11),
                  radius: 14,
                  child: Row(
                    children: [
                      AppAvatar(
                        name: log.actor,
                        size: 30,
                        colorIndex: log.tone,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${log.actor} ${log.action(store.language)} · ${log.target}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                      Text(
                        l10n.relativeDate(log.date),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textFaint, fontSize: 8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  String _weekday(int weekday, AppLanguage language) {
    const ar = ['اث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final labels = language == AppLanguage.ar ? ar : en;
    return labels[(weekday - 1).clamp(0, 6)];
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageRequests extends StatelessWidget {
  const _ManageRequests({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final requests = List.of(store.requests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.t('adminRequests'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            MetaChip(
              label: '${requests.length}',
              color: AppColors.primaryBright,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...requests.map(
          (request) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: RequestCard(
              request: request,
              showRequester: true,
              onTap: () => _openEditor(context, request),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEditor(BuildContext context, ServiceRequest request) async {
    await showAppSheet<void>(
      context,
      child: _RequestEditorSheet(request: request),
    );
  }
}

class _RequestEditorSheet extends StatefulWidget {
  const _RequestEditorSheet({required this.request});

  final ServiceRequest request;

  @override
  State<_RequestEditorSheet> createState() => _RequestEditorSheetState();
}

class _RequestEditorSheetState extends State<_RequestEditorSheet> {
  late RequestStatus _status = widget.request.status;
  late final _priceController = TextEditingController(
    text: widget.request.quotePrice?.toStringAsFixed(0) ?? '',
  );
  late final _durationController = TextEditingController(
    text: widget.request.quoteDuration,
  );
  late final _notesController = TextEditingController(
    text: widget.request.adminNotes,
  );

  @override
  void dispose() {
    _priceController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.request.serviceTitle(store.language),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 3),
          Text(
            '${widget.request.trackingCode} · ${widget.request.requesterName}',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<RequestStatus>(
            initialValue: _status,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('status')),
            items: RequestStatus.values
                .map(
                  (status) => DropdownMenuItem<RequestStatus>(
                    value: status,
                    child: Text(
                      l10n.requestStatus(status),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _status = value ?? _status),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.t('priceLabel')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _durationController,
                  decoration: InputDecoration(
                    labelText: l10n.t('durationLabel'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.t('adminNotes')),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: l10n.t('save'),
            icon: Icons.save_rounded,
            expand: true,
            onPressed: () {
              final price = double.tryParse(_priceController.text.trim());
              store.updateRequestStatus(
                widget.request.id,
                _status,
                quotePrice: price,
                quoteDuration: _durationController.text.trim(),
                adminNotes: _notesController.text.trim(),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('requestUpdated'));
            },
          ),
        ],
      ),
    );
  }
}

class _ManageServices extends StatelessWidget {
  const _ManageServices({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.t('adminServices'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _openEditor(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('addService')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...store.services.map(
          (service) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: AppUtils.toneGradient(service.colorIndex),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      AppUtils.serviceIcon(service.iconKey),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title(store.language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          service.price == null
                              ? l10n.t('priceOnRequest')
                              : AppUtils.price(service.price, l10n.t('sar')),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.emerald, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => showServiceSheet(context, service),
                    icon: const Icon(Icons.visibility_rounded, size: 18),
                    color: AppColors.textMuted,
                  ),
                  IconButton(
                    onPressed: () => _openEditor(context, service: service),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    color: AppColors.primaryBright,
                  ),
                  IconButton(
                    onPressed: () => _confirmDelete(context, service),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    color: AppColors.rose,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEditor(BuildContext context, {Service? service}) async {
    await showAppSheet<void>(
      context,
      child: _ServiceEditorSheet(service: service),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Service service) async {
    final store = context.read<AppStore>();
    final l10n = store.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.t('delete')),
        content: Text(l10n.t('deleteConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    store.deleteService(service.id);
    showAppSnack(context, l10n.t('serviceDeleted'));
  }
}

class _ServiceEditorSheet extends StatefulWidget {
  const _ServiceEditorSheet({this.service});

  final Service? service;

  @override
  State<_ServiceEditorSheet> createState() => _ServiceEditorSheetState();
}

class _ServiceEditorSheetState extends State<_ServiceEditorSheet> {
  late final _titleAr = TextEditingController(
    text: widget.service?.titleAr ?? '',
  );
  late final _titleEn = TextEditingController(
    text: widget.service?.titleEn ?? '',
  );
  late final _descAr = TextEditingController(
    text: widget.service?.descriptionAr ?? '',
  );
  late final _descEn = TextEditingController(
    text: widget.service?.descriptionEn ?? '',
  );
  late final _featuresAr = TextEditingController(
    text: widget.service?.featuresAr.join(', ') ?? '',
  );
  late final _featuresEn = TextEditingController(
    text: widget.service?.featuresEn.join(', ') ?? '',
  );
  late final _price = TextEditingController(
    text: widget.service?.price?.toStringAsFixed(0) ?? '',
  );
  late final _durationAr = TextEditingController(
    text: widget.service?.durationAr ?? '',
  );
  late final _durationEn = TextEditingController(
    text: widget.service?.durationEn ?? '',
  );
  late String? _departmentId = widget.service?.departmentId;
  late bool _featured = widget.service?.featured ?? false;

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    _descAr.dispose();
    _descEn.dispose();
    _featuresAr.dispose();
    _featuresEn.dispose();
    _price.dispose();
    _durationAr.dispose();
    _durationEn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    _departmentId ??= store.departments.first.id;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.service == null
                ? l10n.t('addService')
                : l10n.t('editService'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleAr,
            decoration: InputDecoration(labelText: l10n.t('serviceTitleAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _titleEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('serviceTitleEn')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _descAr,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.t('serviceDescAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _descEn,
            maxLines: 2,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('serviceDescEn')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _featuresAr,
            decoration: InputDecoration(labelText: l10n.t('featuresLabel')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _featuresEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('featuresLabel')),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            initialValue: _departmentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('department')),
            items: store.departments
                .map(
                  (department) => DropdownMenuItem<String>(
                    value: department.id,
                    child: Text(
                      department.name(store.language),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _departmentId = value),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.t('priceLabel')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _durationAr,
                  decoration: InputDecoration(
                    labelText: l10n.t('durationArPlaceholder'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _durationEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: l10n.t('durationEnPlaceholder'),
            ),
          ),
          SwitchListTile(
            value: _featured,
            onChanged: (value) => setState(() => _featured = value),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.t('featured'),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          GradientButton(
            label: l10n.t('saveService'),
            icon: Icons.save_rounded,
            expand: true,
            onPressed: () {
              if (_titleAr.text.trim().isEmpty ||
                  _titleEn.text.trim().isEmpty) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.saveService(
                Service(
                  id: widget.service?.id ?? DemoData.newId('srv'),
                  titleAr: _titleAr.text.trim(),
                  titleEn: _titleEn.text.trim(),
                  descriptionAr: _descAr.text.trim(),
                  descriptionEn: _descEn.text.trim(),
                  featuresAr: _featuresAr.text
                      .split(',')
                      .map((item) => item.trim())
                      .where((item) => item.isNotEmpty)
                      .toList(),
                  featuresEn: _featuresEn.text
                      .split(',')
                      .map((item) => item.trim())
                      .where((item) => item.isNotEmpty)
                      .toList(),
                  departmentId: _departmentId ?? store.departments.first.id,
                  iconKey: widget.service?.iconKey ?? 'auto_awesome',
                  colorIndex:
                      widget.service?.colorIndex ?? store.services.length,
                  price: double.tryParse(_price.text.trim()),
                  durationAr: _durationAr.text.trim(),
                  durationEn: _durationEn.text.trim(),
                  featured: _featured,
                ),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('serviceSaved'));
            },
          ),
        ],
      ),
    );
  }
}

class _ManagePortfolio extends StatelessWidget {
  const _ManagePortfolio({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.t('adminPortfolio'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _openEditor(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('add')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...store.portfolio.map(
          (project) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppUtils.toneGradient(project.colorIndex),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.work_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title(store.language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${project.type(store.language)} · ${project.year}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => showProjectSheet(context, project),
                    icon: const Icon(Icons.visibility_rounded, size: 18),
                    color: AppColors.textMuted,
                  ),
                  IconButton(
                    onPressed: () => _openEditor(context, project: project),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    color: AppColors.primaryBright,
                  ),
                  IconButton(
                    onPressed: () {
                      store.deletePortfolio(project.id);
                      showAppSnack(context, l10n.t('delete'));
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    color: AppColors.rose,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEditor(
    BuildContext context, {
    PortfolioProject? project,
  }) async {
    await showAppSheet<void>(
      context,
      child: _PortfolioEditorSheet(project: project),
    );
  }
}

class _PortfolioEditorSheet extends StatefulWidget {
  const _PortfolioEditorSheet({this.project});

  final PortfolioProject? project;

  @override
  State<_PortfolioEditorSheet> createState() => _PortfolioEditorSheetState();
}

class _PortfolioEditorSheetState extends State<_PortfolioEditorSheet> {
  late final _titleAr = TextEditingController(
    text: widget.project?.titleAr ?? '',
  );
  late final _titleEn = TextEditingController(
    text: widget.project?.titleEn ?? '',
  );
  late final _descAr = TextEditingController(
    text: widget.project?.descriptionAr ?? '',
  );
  late final _descEn = TextEditingController(
    text: widget.project?.descriptionEn ?? '',
  );
  late final _typeAr = TextEditingController(
    text: widget.project?.typeAr ?? '',
  );
  late final _typeEn = TextEditingController(
    text: widget.project?.typeEn ?? '',
  );
  late final _servicesAr = TextEditingController(
    text: widget.project?.servicesAr ?? '',
  );
  late final _servicesEn = TextEditingController(
    text: widget.project?.servicesEn ?? '',
  );
  late final _year = TextEditingController(
    text: '${widget.project?.year ?? DateTime.now().year}',
  );
  late bool _completed = widget.project?.completed ?? true;

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    _descAr.dispose();
    _descEn.dispose();
    _typeAr.dispose();
    _typeEn.dispose();
    _servicesAr.dispose();
    _servicesEn.dispose();
    _year.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('adminPortfolio'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleAr,
            decoration: InputDecoration(labelText: l10n.t('titleAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _titleEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('titleEn')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _descAr,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.t('bodyAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _descEn,
            maxLines: 2,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('bodyEn')),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _typeAr,
                  decoration: InputDecoration(labelText: l10n.t('category')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _typeEn,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l10n.t('category')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _servicesAr,
            decoration: InputDecoration(labelText: l10n.t('projectServices')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _servicesEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('projectServices')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _year,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.t('projectYear')),
          ),
          SwitchListTile(
            value: _completed,
            onChanged: (value) => setState(() => _completed = value),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.t('projectCompleted'),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          GradientButton(
            label: l10n.t('save'),
            icon: Icons.save_rounded,
            expand: true,
            onPressed: () {
              if (_titleAr.text.trim().isEmpty) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.savePortfolio(
                PortfolioProject(
                  id: widget.project?.id ?? DemoData.newId('pf'),
                  titleAr: _titleAr.text.trim(),
                  titleEn: _titleEn.text.trim(),
                  descriptionAr: _descAr.text.trim(),
                  descriptionEn: _descEn.text.trim(),
                  typeAr: _typeAr.text.trim(),
                  typeEn: _typeEn.text.trim(),
                  servicesAr: _servicesAr.text.trim(),
                  servicesEn: _servicesEn.text.trim(),
                  year: int.tryParse(_year.text.trim()) ?? DateTime.now().year,
                  colorIndex:
                      widget.project?.colorIndex ?? store.portfolio.length,
                  departmentId:
                      widget.project?.departmentId ?? DemoData.progDev,
                  completed: _completed,
                  featured: widget.project?.featured ?? false,
                ),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('portfolioSaved'));
            },
          ),
        ],
      ),
    );
  }
}

class _ManageNews extends StatelessWidget {
  const _ManageNews({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.t('adminNews'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _openEditor(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('addNews')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...store.news.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      AppUtils.newsIcon(item.category),
                      color: AppColors.primaryBright,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title(store.language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${l10n.newsCategory(item.category)} · ${l10n.date(item.date)}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => showNewsSheet(context, item),
                    icon: const Icon(Icons.visibility_rounded, size: 18),
                    color: AppColors.textMuted,
                  ),
                  IconButton(
                    onPressed: () => _openEditor(context, item: item),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    color: AppColors.primaryBright,
                  ),
                  IconButton(
                    onPressed: () {
                      store.deleteNews(item.id);
                      showAppSnack(context, l10n.t('newsDeleted'));
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    color: AppColors.rose,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEditor(BuildContext context, {NewsItem? item}) async {
    await showAppSheet<void>(context, child: _NewsEditorSheet(item: item));
  }
}

class _NewsEditorSheet extends StatefulWidget {
  const _NewsEditorSheet({this.item});

  final NewsItem? item;

  @override
  State<_NewsEditorSheet> createState() => _NewsEditorSheetState();
}

class _NewsEditorSheetState extends State<_NewsEditorSheet> {
  late final _titleAr = TextEditingController(text: widget.item?.titleAr ?? '');
  late final _titleEn = TextEditingController(text: widget.item?.titleEn ?? '');
  late final _bodyAr = TextEditingController(text: widget.item?.bodyAr ?? '');
  late final _bodyEn = TextEditingController(text: widget.item?.bodyEn ?? '');
  late NewsCategory _category = widget.item?.category ?? NewsCategory.news;

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    _bodyAr.dispose();
    _bodyEn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('addNews'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleAr,
            decoration: InputDecoration(labelText: l10n.t('titleAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _titleEn,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('titleEn')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _bodyAr,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.t('bodyAr')),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _bodyEn,
            maxLines: 3,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.t('bodyEn')),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<NewsCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('category')),
            items: NewsCategory.values
                .map(
                  (category) => DropdownMenuItem<NewsCategory>(
                    value: category,
                    child: Text(
                      l10n.newsCategory(category),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: l10n.t('publish'),
            icon: Icons.publish_rounded,
            expand: true,
            onPressed: () {
              if (_titleAr.text.trim().isEmpty) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.saveNews(
                NewsItem(
                  id: widget.item?.id ?? DemoData.newId('news'),
                  titleAr: _titleAr.text.trim(),
                  titleEn: _titleEn.text.trim(),
                  bodyAr: _bodyAr.text.trim(),
                  bodyEn: _bodyEn.text.trim(),
                  category: _category,
                  author: widget.item?.author ?? store.userName,
                  date: widget.item?.date ?? DateTime.now(),
                ),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('newsSaved'));
            },
          ),
        ],
      ),
    );
  }
}

class _ManageUsers extends StatefulWidget {
  const _ManageUsers({super.key});

  @override
  State<_ManageUsers> createState() => _ManageUsersState();
}

class _ManageUsersState extends State<_ManageUsers> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final users = store.users
        .where(
          (user) =>
              _query.isEmpty ||
              user.name.toLowerCase().contains(_query.toLowerCase()) ||
              user.email.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('adminUsers'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: l10n.t('searchUsers'),
            prefixIcon: const Icon(Icons.search_rounded, size: 19),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        ...users.map(
          (user) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Row(
                children: [
                  AppAvatar(
                    name: user.name,
                    size: 38,
                    colorIndex: user.role.index * 2,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          user.email,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<UserRole>(
                    value: user.role,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AppColors.cardRaised,
                    style: const TextStyle(fontSize: 10.5),
                    items: UserRole.values
                        .map(
                          (role) => DropdownMenuItem<UserRole>(
                            value: role,
                            child: Text(l10n.role(role)),
                          ),
                        )
                        .toList(),
                    onChanged: (role) {
                      if (role == null) return;
                      store.updateUserRole(user.id, role);
                      showAppSnack(context, l10n.t('roleUpdated'));
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ManageCoupons extends StatelessWidget {
  const _ManageCoupons({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.t('adminCoupons'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _openCreate(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('addCoupon')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...store.coupons.map(
          (coupon) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(13),
              radius: 16,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: coupon.isActive
                          ? AppColors.emeraldGradient
                          : LinearGradient(
                              colors: [
                                AppColors.textFaint.withValues(alpha: 0.3),
                                AppColors.textFaint.withValues(alpha: 0.1),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.local_offer_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coupon.code,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontFamily: 'SpaceGrotesk',
                          ),
                        ),
                        Text(
                          '${coupon.valueLabel} · ${l10n.date(coupon.expiresAt)}${coupon.used ? ' · ${l10n.t('statusUsed')}' : ''}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: coupon.used
                                    ? AppColors.rose
                                    : AppColors.textMuted,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: coupon.code));
                      showAppSnack(context, l10n.t('copied'));
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    await showAppSheet<void>(context, child: const _CouponSheet());
  }
}

class _CouponSheet extends StatefulWidget {
  const _CouponSheet();

  @override
  State<_CouponSheet> createState() => _CouponSheetState();
}

class _CouponSheetState extends State<_CouponSheet> {
  final _codeController = TextEditingController();
  final _valueController = TextEditingController(text: '15');
  final _daysController = TextEditingController(text: '30');

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('addCoupon'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.t('couponCode'),
              hintText: 'ROBOT15',
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _valueController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.t('discountPercent'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _daysController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.t('validityDays'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: l10n.t('createCoupon'),
            icon: Icons.add_rounded,
            expand: true,
            onPressed: () {
              final code = _codeController.text.trim().toUpperCase();
              final value = double.tryParse(_valueController.text.trim());
              final days = int.tryParse(_daysController.text.trim());
              if (code.isEmpty || value == null || days == null) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.saveCoupon(
                Coupon(
                  code: code,
                  discountType: 'percent',
                  value: value,
                  expiresAt: DateTime.now().add(Duration(days: days)),
                  source: 'admin',
                ),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('couponCreated'));
            },
          ),
        ],
      ),
    );
  }
}

class _ManageReviews extends StatelessWidget {
  const _ManageReviews({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.t('adminReviews'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...store.reviews.map(
          (review) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              radius: 17,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppAvatar(
                        name: review.reviewer,
                        size: 32,
                        colorIndex: review.rating,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review.reviewer,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              review.serviceTitle,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 9,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      for (var i = 0; i < review.rating; i++)
                        const Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: AppColors.amber,
                        ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    review.comment,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      MetaChip(
                        label: review.isPublished
                            ? l10n.t('publish')
                            : l10n.t('unpublish'),
                        color: review.isPublished
                            ? AppColors.emerald
                            : AppColors.amber,
                        dense: true,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          store.moderateReview(review.id, !review.isPublished);
                          showAppSnack(
                            context,
                            review.isPublished
                                ? l10n.t('reviewHidden')
                                : l10n.t('reviewPublished'),
                          );
                        },
                        child: Text(
                          review.isPublished
                              ? l10n.t('unpublish')
                              : l10n.t('publish'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
