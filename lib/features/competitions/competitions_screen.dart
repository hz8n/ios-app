import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/localization/l10n.dart';
import '../../core/utils/app_utils.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/content_cards.dart';
import 'quiz_screen.dart';

class CompetitionsScreen extends StatefulWidget {
  const CompetitionsScreen({super.key});

  @override
  State<CompetitionsScreen> createState() => _CompetitionsScreenState();
}

class _CompetitionsScreenState extends State<CompetitionsScreen> {
  int _tab = 0;
  int _range = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final me = store.leaderboard.where((entry) => entry.id == 'me').toList();
    final rank = me.isEmpty
        ? '-'
        : '${store.leaderboard.indexWhere((entry) => entry.id == 'me') + 1}';

    return SingleChildScrollView(
      key: const PageStorageKey('competitions-scroll'),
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
                  l10n.t('compTitle'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.t('compSubtitle'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                _CompetitionHero(store: store),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.bolt_rounded,
                        value: AppUtils.number(store.userPoints),
                        label: l10n.t('pointsShort'),
                        color: AppColors.amber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.leaderboard_rounded,
                        value: rank,
                        label: l10n.t('rank'),
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.card_giftcard_rounded,
                        value:
                            '${store.coupons.where((c) => c.isActive).length}',
                        label: l10n.t('coupons'),
                        color: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.035),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                children: [
                  _TabButton(
                    label: l10n.t('compOfficialTab'),
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TabButton(
                    label: l10n.t('compPracticeTab'),
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                  _TabButton(
                    label: l10n.t('compLeaderboardTab'),
                    selected: _tab == 2,
                    onTap: () => setState(() => _tab = 2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: switch (_tab) {
                0 => _QuizList(
                  key: const ValueKey('official'),
                  quizzes: store.officialQuizzes,
                ),
                1 => _QuizList(
                  key: const ValueKey('practice'),
                  quizzes: store.practiceQuizzes,
                ),
                _ => _Leaderboard(
                  key: const ValueKey('leaderboard'),
                  entries: _sortedEntries(store),
                  range: _range,
                  onRange: (value) => setState(() => _range = value),
                  language: store.language,
                  l10n: l10n,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  List<LeaderboardEntry> _sortedEntries(AppStore store) {
    final list = List.of(store.leaderboard);
    if (_range == 1) {
      list.sort(
        (a, b) => (b.wins * 80 + b.points ~/ 4).compareTo(
          a.wins * 80 + a.points ~/ 4,
        ),
      );
    } else if (_range == 2) {
      list.sort((a, b) => (b.points ~/ 2).compareTo(a.points ~/ 2));
    } else {
      list.sort((a, b) => b.points.compareTo(a.points));
    }
    return list;
  }
}

class _CompetitionHero extends StatelessWidget {
  const _CompetitionHero({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = store.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF4C1D95), Color(0xFF11132A), Color(0xFF0B3A4A)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.t('leaderboardTitle')} · ${l10n.t('rankWeekly')}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.t('homeCompTitle'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    MetaChip(
                      label:
                          '${store.officialQuizzes.length} ${l10n.t('compOfficialTab')}',
                      color: AppColors.amber,
                      dense: true,
                    ),
                    const SizedBox(width: 6),
                    MetaChip(
                      label:
                          '${store.practiceQuizzes.length} ${l10n.t('compPracticeTab')}',
                      color: AppColors.cyan,
                      dense: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 32,
              color: AppColors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
      radius: 18,
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900, fontSize: 17),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.35))
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? AppColors.primaryBright : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizList extends StatelessWidget {
  const _QuizList({super.key, required this.quizzes});

  final List<Quiz> quizzes;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: quizzes
              .map(
                (quiz) => SizedBox(
                  width: width,
                  child: QuizCard(
                    quiz: quiz,
                    onStart: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(quiz: quiz),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({
    super.key,
    required this.entries,
    required this.range,
    required this.onRange,
    required this.language,
    required this.l10n,
  });

  final List<LeaderboardEntry> entries;
  final int range;
  final ValueChanged<int> onRange;
  final AppLanguage language;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final labels = [
      l10n.t('rankAll'),
      l10n.t('rankWeekly'),
      l10n.t('rankMonthly'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(labels.length, (index) {
            final selected = range == index;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 7),
              child: ChoiceChip(
                label: Text(labels[index]),
                selected: selected,
                onSelected: (_) => onRange(index),
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.primaryBright
                      : AppColors.textMuted,
                ),
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                backgroundColor: Colors.white.withValues(alpha: 0.03),
                side: BorderSide(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.06),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        if (entries.length >= 3)
          _Podium(entries: entries.take(3).toList(), language: language),
        if (entries.length >= 3) const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < entries.length; i++)
                _LeaderRow(
                  rank: i + 1,
                  entry: entries[i],
                  language: language,
                  isMe: entries[i].id == 'me',
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            l10n.t('pointsEarned'),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textFaint),
          ),
        ),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.entries, required this.language});

  final List<LeaderboardEntry> entries;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final order = [entries[1], entries[0], entries[2]];
    final heights = [88.0, 112.0, 72.0];
    final medals = [
      AppColors.textMuted,
      AppColors.amber,
      const Color(0xFFCD7F32),
    ];
    final ranks = [2, 1, 3];

    return SizedBox(
      height: 185,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(3, (i) {
          final entry = order[i];
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppAvatar(
                  name: entry.name(language),
                  size: i == 1 ? 58 : 46,
                  colorIndex: entry.colorIndex,
                  ring: i == 1,
                ),
                const SizedBox(height: 6),
                Text(
                  entry.name(language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: i == 1 ? 12 : 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${entry.points}',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: medals[i],
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  height: heights[i],
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        medals[i].withValues(alpha: 0.35),
                        medals[i].withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    border: Border.all(color: medals[i].withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        color: medals[i],
                        size: 22,
                      ),
                      Text(
                        '#${ranks[i]}',
                        style: TextStyle(
                          color: medals[i],
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.rank,
    required this.entry,
    required this.language,
    required this.isMe,
  });

  final int rank;
  final LeaderboardEntry entry;
  final AppLanguage language;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary.withValues(alpha: 0.09) : null,
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.045)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: rank <= 3 ? AppColors.amber : AppColors.textFaint,
              ),
            ),
          ),
          AppAvatar(
            name: entry.name(language),
            size: 32,
            colorIndex: entry.colorIndex,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name(language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isMe)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 5),
                        child: MetaChip(
                          label: L10n(language).t('you'),
                          color: AppColors.primaryBright,
                          dense: true,
                        ),
                      ),
                  ],
                ),
                Text(
                  '${entry.wins} × ${l10nWins(context)}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textFaint, fontSize: 9),
                ),
              ],
            ),
          ),
          Text(
            '${entry.points}',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w900, color: AppColors.amber),
          ),
        ],
      ),
    );
  }

  String l10nWins(BuildContext context) {
    final store = context.read<AppStore>();
    return store.l10n.t('wins');
  }
}
