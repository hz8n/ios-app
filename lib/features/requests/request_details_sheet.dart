import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

Future<void> showRequestDetailsSheet(BuildContext context, String requestId) {
  return showAppSheet<void>(
    context,
    child: _RequestDetailsSheet(requestId: requestId),
  );
}

class _RequestDetailsSheet extends StatefulWidget {
  const _RequestDetailsSheet({required this.requestId});

  final String requestId;

  @override
  State<_RequestDetailsSheet> createState() => _RequestDetailsSheetState();
}

class _RequestDetailsSheetState extends State<_RequestDetailsSheet> {
  final _reviewController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final matches = store.requests.where((r) => r.id == widget.requestId);
    if (matches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.t('noData')),
      );
    }
    final request = matches.first;
    final statusColor = AppUtils.statusColor(request.status);
    final price = request.finalPrice ?? request.quotePrice;
    final steps = [
      l10n.t('stepNew'),
      l10n.t('stepReview'),
      l10n.t('stepQuote'),
      l10n.t('stepWork'),
      l10n.t('stepDone'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.serviceTitle(store.language),
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900, height: 1.35),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        StatusChip(
                          labelAr: l10n.requestStatus(request.status),
                          labelEn: l10n.requestStatus(request.status),
                          color: statusColor,
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: request.trackingCode),
                            );
                            showAppSnack(context, l10n.t('copied'));
                          },
                          child: Row(
                            children: [
                              Icon(
                                Icons.copy_rounded,
                                size: 12,
                                color: AppColors.textFaint,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                request.trackingCode,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: AppColors.textMuted,
                                      letterSpacing: 0.4,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (request.status == RequestStatus.cancelled)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.rose.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.rose.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cancel_rounded,
                    color: AppColors.rose,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.t('statusCancelled'),
                    style: const TextStyle(
                      color: AppColors.rose,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            _Timeline(steps: steps, currentStep: request.status.step),
          const SizedBox(height: 18),
          _SectionLabel(label: l10n.t('requestDetails')),
          const SizedBox(height: 8),
          GlassCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                _InfoRow(
                  label: l10n.t('serviceLabel'),
                  value: request.serviceTitle(store.language),
                ),
                _InfoRow(
                  label: l10n.t('requesterLabel'),
                  value: request.requesterName,
                ),
                _InfoRow(
                  label: l10n.t('contactLabel'),
                  value: request.contact,
                  ltr: true,
                ),
                _InfoRow(
                  label: l10n.t('createdAt'),
                  value: l10n.date(request.createdAt),
                ),
                _InfoRow(
                  label: l10n.t('status'),
                  value: l10n.requestStatus(request.status),
                  color: statusColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SectionLabel(label: l10n.t('projectDescription')),
          const SizedBox(height: 6),
          Text(
            request.description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.7),
          ),
          if (request.requirements.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionLabel(label: l10n.t('requirements')),
            const SizedBox(height: 6),
            Text(
              request.requirements,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(height: 1.7),
            ),
          ],
          if (request.attachmentName != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 16,
                    color: AppColors.cyan,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      request.attachmentName!,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (request.adminNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: AppColors.primaryBright,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.t('adminNotes'),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryBright,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    request.adminNotes,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.6),
                  ),
                ],
              ),
            ),
          ],
          if (request.couponCode != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.local_offer_rounded,
                  size: 15,
                  color: AppColors.emerald,
                ),
                const SizedBox(width: 6),
                Text(
                  '${l10n.t('couponCode')}: ${request.couponCode}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.emerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (request.discountAmount > 0) ...[
                  const SizedBox(width: 6),
                  Text(
                    '- ${AppUtils.price(request.discountAmount, l10n.t('sar'))}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ],
          if (price != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.emerald.withValues(alpha: 0.12),
                    AppColors.cyan.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.emerald.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.payments_rounded,
                      color: AppColors.emerald,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.status == RequestStatus.awaitingApproval
                              ? l10n.t('quotePrice')
                              : l10n.t('finalPrice'),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                        Text(
                          AppUtils.price(price, l10n.t('sar')),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: AppColors.emerald,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (request.quoteDuration.isNotEmpty)
                    MetaChip(
                      label: request.quoteDuration,
                      icon: Icons.schedule_rounded,
                      color: AppColors.cyan,
                    ),
                ],
              ),
            ),
          ],
          if (request.status == RequestStatus.awaitingApproval) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      store.declineQuote(request.id);
                      showAppSnack(context, l10n.t('orderCancelled'));
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.rose,
                      side: BorderSide(
                        color: AppColors.rose.withValues(alpha: 0.4),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l10n.t('declineQuote')),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: GradientButton(
                    label: l10n.t('approveQuote'),
                    icon: Icons.check_rounded,
                    onPressed: () {
                      store.approveQuote(request.id);
                      showAppSnack(context, l10n.t('orderApproved'));
                    },
                  ),
                ),
              ],
            ),
          ],
          if (request.status == RequestStatus.inProgress) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => _showRevisionDialog(context, store, request.id),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: Text(l10n.t('requestRevision')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.amber,
                side: BorderSide(
                  color: AppColors.amber.withValues(alpha: 0.35),
                ),
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
          if (request.status == RequestStatus.completed) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                showAppSnack(context, l10n.t('fileReady'));
              },
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(l10n.t('downloadFile')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.cyan,
                side: BorderSide(color: AppColors.cyan.withValues(alpha: 0.35)),
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            const SizedBox(height: 16),
            if (request.reviewRating == null)
              _ReviewForm(
                rating: _rating,
                controller: _reviewController,
                onRating: (value) => setState(() => _rating = value),
                onSubmit: () {
                  store.submitReview(
                    request.id,
                    _rating,
                    _reviewController.text.trim(),
                  );
                  showAppSnack(context, l10n.t('reviewThanks'));
                },
              )
            else
              GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          Icon(
                            i < request.reviewRating!
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 18,
                            color: AppColors.amber,
                          ),
                        const Spacer(),
                        MetaChip(
                          label: l10n.t('reviews'),
                          color: AppColors.emerald,
                          dense: true,
                        ),
                      ],
                    ),
                    if ((request.reviewComment ?? '').isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        request.reviewComment!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(height: 1.6),
                      ),
                    ],
                  ],
                ),
              ),
          ],
          if (request.clientFeedback.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionLabel(label: l10n.t('clientFeedback')),
            const SizedBox(height: 5),
            Text(
              request.clientFeedback,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(height: 1.6, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showRevisionDialog(
    BuildContext context,
    AppStore store,
    String requestId,
  ) async {
    final l10n = store.l10n;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.t('requestRevision')),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(hintText: l10n.t('reviewHint')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.t('cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.t('send')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty || !context.mounted) return;
    store.requestRevision(requestId, result);
    showAppSnack(context, l10n.t('revisionRequested'));
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps, required this.currentStep});

  final List<String> steps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (index) {
          final done = index <= currentStep;
          final active = index == currentStep;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (index > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: done
                              ? AppColors.primary.withValues(alpha: 0.6)
                              : Colors.white.withValues(alpha: 0.07),
                        ),
                      ),
                    Container(
                      width: active ? 24 : 20,
                      height: active ? 24 : 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done
                            ? AppColors.primary
                            : Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                          color: done
                              ? AppColors.primaryBright
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : Icons.circle,
                        size: done ? 12 : 6,
                        color: done ? Colors.white : AppColors.textFaint,
                      ),
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < currentStep
                              ? AppColors.primary.withValues(alpha: 0.6)
                              : Colors.white.withValues(alpha: 0.07),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8.5,
                    height: 1.3,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                    color: done ? AppColors.textSoft : AppColors.textFaint,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ReviewForm extends StatelessWidget {
  const _ReviewForm({
    required this.rating,
    required this.controller,
    required this.onRating,
    required this.onSubmit,
  });

  final int rating;
  final TextEditingController controller;
  final ValueChanged<int> onRating;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppStore>().l10n;
    return GlassCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('reviewTitle'),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => onRating(index + 1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                icon: Icon(
                  index < rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: AppColors.amber,
                  size: 27,
                ),
              );
            }),
          ),
          TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(hintText: l10n.t('reviewHint')),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onSubmit,
              child: Text(l10n.t('submitReview')),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.color,
    this.ltr = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textDirection: ltr ? TextDirection.ltr : null,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color ?? AppColors.textSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
