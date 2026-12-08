import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    this.onTap,
    this.width,
    this.compact = false,
  });

  final Service service;
  final VoidCallback? onTap;
  final double? width;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final isFav = store.isServiceFavorite(service.id);
    final tone = AppUtils.toneColor(service.colorIndex);

    final card = GlassCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 16 : 19),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: compact ? 42 : 48,
                height: compact ? 42 : 48,
                decoration: BoxDecoration(
                  gradient: AppUtils.toneGradient(service.colorIndex),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: tone.withValues(alpha: 0.32),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  AppUtils.serviceIcon(service.iconKey),
                  color: Colors.white,
                  size: compact ? 21 : 24,
                ),
              ),
              const Spacer(),
              _FavoriteButton(
                active: isFav,
                onTap: () => store.toggleFavoriteService(service.id),
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 15),
          Text(
            service.title(store.language),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.35,
              fontSize: compact ? 14.5 : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            service.description(store.language),
            maxLines: compact ? 2 : 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(height: 1.55, fontSize: compact ? 11.5 : null),
          ),
          SizedBox(height: compact ? 10 : 14),
          Row(
            children: [
              Flexible(
                child: MetaChip(
                  label: service.duration(store.language),
                  icon: Icons.schedule_rounded,
                  color: AppColors.cyan,
                  dense: compact,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: service.price != null
                    ? MetaChip(
                        label: AppUtils.price(service.price, l10n.t('sar')),
                        color: AppColors.emerald,
                        dense: compact,
                      )
                    : MetaChip(
                        label: l10n.t('priceOnRequest'),
                        color: AppColors.amber,
                        dense: compact,
                      ),
              ),
            ],
          ),
        ],
      ),
    );

    if (width == null) return card;
    return SizedBox(width: width, child: card);
  }
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, this.onTap, this.width});

  final PortfolioProject project;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isFav = store.isProjectFavorite(project.id);

    final card = GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 132,
            decoration: BoxDecoration(
              gradient: AppUtils.toneGradient(project.colorIndex),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _CoverPatternPainter()),
                ),
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      project.type(store.language),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: _FavoriteButton(
                    active: isFav,
                    onTap: () => store.toggleFavoriteProject(project.id),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 14,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.title(store.language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      Text(
                        '${project.year}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.description(store.language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(height: 1.55),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      project.completed
                          ? Icons.check_circle_rounded
                          : Icons.timelapse_rounded,
                      size: 14,
                      color: project.completed
                          ? AppColors.emerald
                          : AppColors.amber,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      project.completed
                          ? store.l10n.t('projectCompleted')
                          : store.l10n.t('projectInProgress'),
                      style: TextStyle(
                        color: project.completed
                            ? AppColors.emerald
                            : AppColors.amber,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        project.services(store.language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (width == null) return card;
    return SizedBox(width: width, child: card);
  }
}

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.member, this.onTap});

  final TeamMember member;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(
            name: member.name(store.language),
            size: 58,
            colorIndex: member.colorIndex,
            ring: member.isLead,
          ),
          const SizedBox(height: 12),
          Text(
            member.name(store.language),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            member.role(store.language),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
          if (member.isLead) ...[
            const SizedBox(height: 8),
            MetaChip(
              label: store.l10n.t('deptLead'),
              icon: Icons.star_rounded,
              color: AppColors.amber,
              dense: true,
            ),
          ],
        ],
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.item,
    this.onTap,
    this.compact = false,
  });

  final NewsItem item;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 14 : 17),
      radius: 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              AppUtils.newsIcon(item.category),
              color: AppColors.primaryBright,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MetaChip(
                      label: l10n.newsCategory(item.category),
                      color: AppColors.primaryBright,
                      dense: true,
                    ),
                    const Spacer(),
                    Text(
                      l10n.relativeDate(item.date),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textFaint, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  item.title(store.language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, height: 1.4),
                ),
                if (!compact) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.body(store.language),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.5, fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuizCard extends StatelessWidget {
  const QuizCard({super.key, required this.quiz, required this.onStart});

  final Quiz quiz;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final tone = AppUtils.toneColor(quiz.colorIndex);
    final closed = quiz.isOfficial && quiz.attemptsLeft <= 0;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      radius: 24,
      borderColor: quiz.isOfficial ? tone.withValues(alpha: 0.35) : null,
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
                  gradient: AppUtils.toneGradient(quiz.colorIndex),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: tone.withValues(alpha: 0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  AppUtils.categoryIcon(quiz.category),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title(store.language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        MetaChip(
                          label: quiz.isOfficial
                              ? l10n.t('officialBadge')
                              : l10n.t('practiceBadge'),
                          color: quiz.isOfficial
                              ? AppColors.amber
                              : AppColors.cyan,
                          dense: true,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.category(quiz.category),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            quiz.description(store.language),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              MetaChip(
                label: '${quiz.questions.length} ${l10n.t('questionsCount')}',
                icon: Icons.quiz_rounded,
                color: AppColors.blue,
                dense: true,
              ),
              if (quiz.isOfficial)
                MetaChip(
                  label:
                      '${l10n.t('prizeLabel')} ${quiz.prizePercent.toInt()}%',
                  icon: Icons.card_giftcard_rounded,
                  color: AppColors.emerald,
                  dense: true,
                ),
              MetaChip(
                label: '${quiz.attemptsLeft} ${l10n.t('attemptsLeft')}',
                icon: Icons.refresh_rounded,
                color: closed ? AppColors.rose : AppColors.primaryBright,
                dense: true,
              ),
              if (quiz.timeLimitSeconds != null)
                MetaChip(
                  label: '${quiz.timeLimitSeconds}s',
                  icon: Icons.timer_rounded,
                  color: AppColors.pink,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: closed ? null : onStart,
              style: FilledButton.styleFrom(
                backgroundColor: closed
                    ? AppColors.cardSoft
                    : (quiz.isOfficial ? tone : AppColors.primary),
                minimumSize: const Size(0, 44),
              ),
              child: Text(
                closed ? l10n.t('quizNoAttempts') : l10n.t('startChallenge'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.showRequester = false,
  });

  final ServiceRequest request;
  final VoidCallback onTap;
  final bool showRequester;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final statusColor = AppUtils.statusColor(request.status);
    final price = request.finalPrice ?? request.quotePrice;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(17),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.serviceTitle(store.language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                labelAr: l10n.requestStatus(request.status),
                labelEn: l10n.requestStatus(request.status),
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.tag_rounded, size: 13, color: AppColors.textFaint),
              const SizedBox(width: 4),
              Text(
                request.trackingCode,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, letterSpacing: 0.4),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.calendar_today_rounded,
                size: 12,
                color: AppColors.textFaint,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.date(request.createdAt),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, fontSize: 10.5),
              ),
            ],
          ),
          if (showRequester) ...[
            const SizedBox(height: 5),
            Text(
              '${l10n.t('requesterLabel')}: ${request.requesterName}',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (request.status.step + 1) / 5,
              minHeight: 5,
              backgroundColor: AppColors.outlineSoft,
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.payments_rounded,
                size: 15,
                color: price != null ? AppColors.emerald : AppColors.textFaint,
              ),
              const SizedBox(width: 5),
              Text(
                price != null
                    ? AppUtils.price(price, l10n.t('sar'))
                    : l10n.t('noQuoteYet'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: price != null
                      ? AppColors.textSoft
                      : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                l10n.t('viewDetails'),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryBright,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 13,
                color: AppColors.primaryBright,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Icon(
          active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 17,
          color: active ? AppColors.pink : Colors.white,
        ),
      ),
    );
  }
}

class _CoverPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.82, size.height * 0.32),
        22.0 + i * 20,
        paint,
      );
    }
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small helper used across cards for section labels.
String localizedLabel(L10n l10n, AppLanguage language, String ar, String en) =>
    language == AppLanguage.ar ? ar : en;
