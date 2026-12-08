import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/app_menu.dart';
import '../common/content_cards.dart';
import 'request_details_sheet.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, this.initialServiceId});

  final String? initialServiceId;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late int _tab = widget.initialServiceId != null ? 0 : 1;
  int _statusFilter = 0;

  String? _serviceId;
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _notesController = TextEditingController();
  final _couponController = TextEditingController();
  String? _attachmentName;
  Coupon? _coupon;
  String? _couponError;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _serviceId = widget.initialServiceId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final store = context.read<AppStore>();
    _nameController.text = store.isSignedIn ? store.userName : '';
    _contactController.text = store.isSignedIn ? store.userEmail : '';
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _notesController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final pushed = Navigator.of(context).canPop();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: pushed ? 30 : 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Row(
                    children: [
                      if (pushed) ...[
                        RoundAction(
                          icon: Directionality.of(context) == TextDirection.rtl
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('requestsTitle'),
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                  ),
                            ),
                            Text(
                              l10n.t('requestsSubtitle'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (store.isSignedIn)
                        MetaChip(
                          label:
                              '${store.requests.length} ${l10n.t('myRequestsTab')}',
                          color: AppColors.primaryBright,
                          dense: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _SegmentedTabs(
                    labels: [l10n.t('newRequestTab'), l10n.t('myRequestsTab')],
                    index: _tab,
                    onChanged: (value) => setState(() => _tab = value),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: !store.isSignedIn
                        ? _GuestGate(
                            key: const ValueKey('gate'),
                            onSignIn: () => showPersonaSheet(context),
                          )
                        : _tab == 0
                        ? _buildForm(context, store)
                        : _buildRequests(context, store),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    final service = _serviceId == null ? null : store.serviceById(_serviceId!);

    return Column(
      key: const ValueKey('form'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.16),
                AppColors.cyan.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t('requestFormTitle'),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      l10n.t('requestFormSubtitle'),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Label(text: l10n.t('selectService'), required: true),
        const SizedBox(height: 7),
        _ServiceSelector(
          service: service,
          fallback: l10n.t('selectService'),
          language: store.language,
          onTap: _pickService,
        ),
        const SizedBox(height: 14),
        _Label(text: l10n.t('fullName'), required: true),
        const SizedBox(height: 7),
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: l10n.t('fullName'),
            prefixIcon: const Icon(Icons.person_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 12),
        _Label(text: l10n.t('contactInfo'), required: true),
        const SizedBox(height: 7),
        TextField(
          controller: _contactController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: l10n.t('contactHint'),
            prefixIcon: const Icon(Icons.alternate_email_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 12),
        _Label(text: l10n.t('projectDescription'), required: true),
        const SizedBox(height: 7),
        TextField(
          controller: _descriptionController,
          maxLines: 4,
          decoration: InputDecoration(hintText: l10n.t('descriptionHint')),
        ),
        const SizedBox(height: 12),
        _Label(text: l10n.t('requirements'), required: false),
        const SizedBox(height: 7),
        TextField(
          controller: _requirementsController,
          maxLines: 2,
          decoration: InputDecoration(hintText: l10n.t('requirementsHint')),
        ),
        const SizedBox(height: 12),
        _Label(text: l10n.t('notes'), required: false),
        const SizedBox(height: 7),
        TextField(
          controller: _notesController,
          maxLines: 2,
          decoration: InputDecoration(hintText: l10n.t('notes')),
        ),
        const SizedBox(height: 15),
        _Label(text: l10n.t('couponCode'), required: false),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: l10n.t('couponHint'),
                  prefixIcon: const Icon(Icons.local_offer_rounded, size: 18),
                  errorText: _couponError,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _applyCoupon,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 54),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(l10n.t('applyCoupon')),
            ),
          ],
        ),
        if (_coupon != null) ...[
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 15,
                color: AppColors.emerald,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${l10n.t('couponValid')} · ${_coupon!.code} (${_coupon!.valueLabel})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.emerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 15),
        _Label(text: l10n.t('attachment'), required: false),
        const SizedBox(height: 7),
        InkWell(
          onTap: () => setState(() {
            _attachmentName = 'project-brief.pdf';
            showAppSnack(context, l10n.t('fileAttached'));
          }),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.09),
                style: BorderStyle.solid,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.cloud_upload_rounded,
                    color: AppColors.cyan,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _attachmentName ?? l10n.t('attachFile'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        _attachmentName == null
                            ? l10n.t('attachFileHint')
                            : l10n.t('fileAttached'),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_attachmentName != null)
                  IconButton(
                    onPressed: () => setState(() => _attachmentName = null),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (service?.price != null) ...[
          const SizedBox(height: 16),
          _PriceSummary(
            service: service!,
            coupon: _coupon,
            currency: l10n.t('sar'),
          ),
        ],
        const SizedBox(height: 20),
        GradientButton(
          label: l10n.t('submitRequest'),
          icon: Icons.send_rounded,
          expand: true,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            l10n.t('demoPersonaHint'),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textFaint, fontSize: 9),
          ),
        ),
      ],
    );
  }

  Widget _buildRequests(BuildContext context, AppStore store) {
    final l10n = store.l10n;
    final filters = [
      l10n.t('all'),
      l10n.t('pendingRequests'),
      l10n.t('completedRequests'),
    ];
    var list = List.of(store.requests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_statusFilter == 1) {
      list = list.where((request) => request.status.isOpen).toList();
    } else if (_statusFilter == 2) {
      list = list
          .where((request) => request.status == RequestStatus.completed)
          .toList();
    }

    return Column(
      key: const ValueKey('requests'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.zero,
                  itemCount: filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, i) => ChoiceChip(
                    label: Text(filters[i]),
                    selected: _statusFilter == i,
                    onSelected: (_) => setState(() => _statusFilter = i),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _statusFilter == i
                          ? AppColors.primaryBright
                          : AppColors.textMuted,
                    ),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    backgroundColor: Colors.white.withValues(alpha: 0.03),
                    side: BorderSide(
                      color: _statusFilter == i
                          ? AppColors.primary.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: () => setState(() => _tab = 0),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                foregroundColor: AppColors.primaryBright,
              ),
              icon: const Icon(Icons.add_rounded, size: 19),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            title: l10n.t('emptyRequestsTitle'),
            body: l10n.t('emptyRequestsBody'),
            actionLabel: l10n.t('newRequestTab'),
            onAction: () => setState(() => _tab = 0),
          )
        else
          ...list.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RequestCard(
                request: request,
                showRequester: store.isStaff,
                onTap: () => showRequestDetailsSheet(context, request.id),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickService() async {
    final store = context.read<AppStore>();
    final l10n = store.l10n;
    final selected = await showAppSheet<String>(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('selectService'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ...store.services.map(
              (service) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(service.id),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: _serviceId == service.id
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _serviceId == service.id
                              ? AppColors.primary.withValues(alpha: 0.4)
                              : Colors.white.withValues(alpha: 0.07),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: AppUtils.toneGradient(
                                service.colorIndex,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              AppUtils.serviceIcon(service.iconKey),
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.title(store.language),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  service.price == null
                                      ? l10n.t('priceOnRequest')
                                      : AppUtils.price(
                                          service.price,
                                          l10n.t('sar'),
                                        ),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: AppColors.emerald),
                                ),
                              ],
                            ),
                          ),
                          if (_serviceId == service.id)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primaryBright,
                              size: 19,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _serviceId = selected;
      _coupon = null;
      _couponError = null;
      _couponController.clear();
    });
  }

  void _applyCoupon() {
    final store = context.read<AppStore>();
    final l10n = store.l10n;
    final coupon = store.validateCoupon(_couponController.text, _serviceId);
    setState(() {
      _coupon = coupon;
      _couponError = coupon == null ? l10n.t('couponInvalid') : null;
    });
    if (coupon != null) {
      showAppSnack(context, l10n.t('couponValid'));
    }
  }

  Future<void> _submit() async {
    final store = context.read<AppStore>();
    final l10n = store.l10n;
    final service = _serviceId == null ? null : store.serviceById(_serviceId!);
    if (service == null) {
      showAppSnack(context, l10n.t('selectServiceFirst'), error: true);
      return;
    }
    if (_nameController.text.trim().isEmpty ||
        _contactController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      showAppSnack(context, l10n.t('fillRequired'), error: true);
      return;
    }

    final request = await store.submitRequest(
      service: service,
      name: _nameController.text,
      contact: _contactController.text,
      description: _descriptionController.text,
      requirements: _requirementsController.text,
      notes: _notesController.text,
      coupon: _coupon,
      attachmentName: _attachmentName,
    );
    if (!mounted) return;

    _descriptionController.clear();
    _requirementsController.clear();
    _notesController.clear();
    _couponController.clear();
    setState(() {
      _serviceId = null;
      _attachmentName = null;
      _coupon = null;
      _couponError = null;
    });

    await showAppSheet<void>(
      context,
      child: _SuccessSheet(
        request: request,
        onViewRequests: () {
          Navigator.of(context).pop();
          setState(() => _tab = 1);
        },
        onNewRequest: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _GuestGate extends StatelessWidget {
  const _GuestGate({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.25),
                  AppColors.primary.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.lock_person_rounded,
              size: 34,
              color: AppColors.primaryBright,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.t('guestRequestGateTitle'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.t('guestRequestGateBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(height: 1.65, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: l10n.t('switchDemoClient'),
            icon: Icons.login_rounded,
            expand: true,
            onPressed: onSignIn,
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = index == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: selected
                      ? Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        )
                      : null,
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primaryBright
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.required});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textSoft,
            ),
          ),
        ),
        if (required)
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 3),
            child: Text(
              '*',
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _ServiceSelector extends StatelessWidget {
  const _ServiceSelector({
    required this.service,
    required this.fallback,
    required this.language,
    required this.onTap,
  });

  final Service? service;
  final String fallback;
  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: service == null
                ? Colors.white.withValues(alpha: 0.035)
                : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: service == null
                  ? Colors.white.withValues(alpha: 0.09)
                  : AppColors.primary.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: service == null
                      ? LinearGradient(
                          colors: [
                            AppColors.textFaint.withValues(alpha: 0.2),
                            AppColors.textFaint.withValues(alpha: 0.08),
                          ],
                        )
                      : AppUtils.toneGradient(service!.colorIndex),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  service == null
                      ? Icons.touch_app_rounded
                      : AppUtils.serviceIcon(service!.iconKey),
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service?.title(language) ?? fallback,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (service != null)
                      Text(
                        service!.duration(language),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textMuted),
                      )
                    else
                      Text(
                        'Tap to choose',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: AppColors.textFaint),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({
    required this.service,
    required this.coupon,
    required this.currency,
  });

  final Service service;
  final Coupon? coupon;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final base = service.price ?? 0;
    final discount = coupon == null
        ? 0.0
        : (coupon!.isPercent ? base * coupon!.value / 100 : coupon!.value);
    final total = (base - discount).clamp(0.0, double.infinity);
    final l10n = context.watch<AppStore>().l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.emerald.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.emerald.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          _PriceRow(
            label: l10n.t('price'),
            value: AppUtils.price(base, currency),
          ),
          if (discount > 0) ...[
            const SizedBox(height: 5),
            _PriceRow(
              label: l10n.t('couponCode'),
              value: '- ${AppUtils.price(discount, currency)}',
              color: AppColors.emerald,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: Divider(),
          ),
          _PriceRow(
            label: l10n.t('totalRequests'),
            value: AppUtils.price(total, currency),
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color ?? AppColors.textSoft,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              fontSize: bold ? 12.5 : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({
    required this.request,
    required this.onViewRequests,
    required this.onNewRequest,
  });

  final ServiceRequest request;
  final VoidCallback onViewRequests;
  final VoidCallback onNewRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.emerald.withValues(alpha: 0.3),
                  AppColors.emerald.withValues(alpha: 0.04),
                ],
              ),
              border: Border.all(
                color: AppColors.emerald.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.emerald.withValues(alpha: 0.28),
                  blurRadius: 36,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.emerald,
              size: 46,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.t('requestSuccessTitle'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.t('requestSuccessBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted, height: 1.6),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: request.trackingCode));
              showAppSnack(context, l10n.t('copied'));
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.t('trackingCode'),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          request.trackingCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontFamily: 'SpaceGrotesk',
                            color: AppColors.primaryBright,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: AppColors.primaryBright,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: l10n.t('viewMyRequests'),
            icon: Icons.receipt_long_rounded,
            expand: true,
            onPressed: onViewRequests,
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onNewRequest,
              child: Text(l10n.t('newRequestTab')),
            ),
          ),
        ],
      ),
    );
  }
}
