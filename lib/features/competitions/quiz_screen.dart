import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  final Map<String, int> _answers = {};
  Timer? _timer;
  int _secondsLeft = 0;
  QuizOutcome? _outcome;

  Quiz get _quiz => widget.quiz;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    final limit = _quiz.timeLimitSeconds;
    if (limit == null) return;
    _secondsLeft = limit;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsLeft -= 1;
      });
      if (_secondsLeft <= 0) {
        timer.cancel();
        _finish();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _select(int optionIndex) {
    setState(() {
      _answers[_quiz.questions[_index].id] = optionIndex;
    });
  }

  void _next() {
    if (_index >= _quiz.questions.length - 1) {
      _finish();
    } else {
      setState(() => _index += 1);
    }
  }

  void _finish() {
    if (_outcome != null) return;
    _timer?.cancel();
    final outcome = context.read<AppStore>().submitQuiz(_quiz, _answers);
    setState(() => _outcome = outcome);
  }

  void _retry() {
    final store = context.read<AppStore>();
    final live = _liveQuiz(store);
    if (live.attemptsLeft <= 0) return;
    setState(() {
      _index = 0;
      _answers.clear();
      _outcome = null;
    });
    _startTimer();
  }

  Quiz _liveQuiz(AppStore store) {
    final list = _quiz.isOfficial
        ? store.officialQuizzes
        : store.practiceQuizzes;
    return list.firstWhere((q) => q.id == _quiz.id, orElse: () => _quiz);
  }

  Future<void> _confirmClose() async {
    if (_outcome != null) {
      Navigator.of(context).pop();
      return;
    }
    final l10n = context.read<AppStore>().l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.t('quizCloseTitle')),
        content: Text(l10n.t('quizCloseBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.t('quizStay')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.t('quizExit')),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final live = _liveQuiz(store);

    return AppBackground(
      showGrid: false,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                child: Row(
                  children: [
                    RoundAction(
                      icon: Icons.close_rounded,
                      onTap: _confirmClose,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _quiz.title(store.language),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            _quiz.isOfficial
                                ? l10n.t('officialBadge')
                                : l10n.t('practiceBadge'),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (_quiz.timeLimitSeconds != null && _outcome == null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (_secondsLeft <= 10
                                      ? AppColors.rose
                                      : AppColors.primary)
                                  .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                (_secondsLeft <= 10
                                        ? AppColors.rose
                                        : AppColors.primary)
                                    .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer_rounded,
                              size: 15,
                              color: _secondsLeft <= 10
                                  ? AppColors.rose
                                  : AppColors.primaryBright,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _formatTime(_secondsLeft),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _secondsLeft <= 10
                                    ? AppColors.rose
                                    : AppColors.primaryBright,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (_outcome == null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                  child: ContentWidth(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '${l10n.t('quizQuestion')} ${_index + 1}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const Spacer(),
                            Text(
                              '${_index + 1} ${l10n.t('quizOf')} ${_quiz.questions.length}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (_index + 1) / _quiz.questions.length,
                            minHeight: 6,
                            backgroundColor: AppColors.outlineSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ContentWidth(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                    maxWidth: 720,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.04),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _outcome == null
                          ? _QuestionView(
                              key: ValueKey(_index),
                              question: _quiz.questions[_index],
                              selected: _answers[_quiz.questions[_index].id],
                              onSelect: _select,
                              onNext: _next,
                              isLast: _index == _quiz.questions.length - 1,
                              language: store.language,
                              l10n: l10n,
                            )
                          : _ResultView(
                              key: const ValueKey('result'),
                              quiz: _quiz,
                              outcome: _outcome!,
                              attemptsLeft: live.attemptsLeft,
                              onRetry: _retry,
                              onClose: () => Navigator.of(context).pop(),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final minutes = safe ~/ 60;
    final rest = safe % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    super.key,
    required this.question,
    required this.selected,
    required this.onSelect,
    required this.onNext,
    required this.isLast,
    required this.language,
    required this.l10n,
  });

  final Question question;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;
  final bool isLast;
  final AppLanguage language;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final options = question.options(language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MetaChip(
              label: '${question.points} ${l10n.t('pointsShort')}',
              color: AppColors.amber,
              icon: Icons.bolt_rounded,
              dense: true,
            ),
            const SizedBox(width: 6),
            MetaChip(
              label: l10n.t('quizChoose'),
              color: AppColors.cyan,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          question.prompt(language),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.55,
            fontSize: 19,
          ),
        ),
        if (question.codeSnippet != null) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF05030A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cyan.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'code',
                    style: TextStyle(
                      color: AppColors.cyan,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SelectableText(
                    question.codeSnippet!,
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 12,
                      height: 1.6,
                      color: AppColors.textSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        for (var i = 0; i < options.length; i++) ...[
          _OptionTile(
            index: i,
            label: options[i],
            selected: selected == i,
            onTap: () => onSelect(i),
          ),
          const SizedBox(height: 9),
        ],
        const SizedBox(height: 12),
        GradientButton(
          label: isLast ? l10n.t('quizSubmit') : l10n.t('quizNext'),
          icon: isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
          trailingIcon: true,
          expand: true,
          onPressed: selected == null ? null : onNext,
        ),
        if (selected == null) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              l10n.t('quizSelectFirst'),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textFaint),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const _letters = ['A', 'B', 'C', 'D', 'E'];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.2),
                      AppColors.primary.withValues(alpha: 0.06),
                    ],
                  )
                : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.035),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.075),
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.primaryGradient : null,
                  color: selected ? null : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  _letters[index % _letters.length],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: selected ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 19,
                  color: AppColors.primaryBright,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.quiz,
    required this.outcome,
    required this.attemptsLeft,
    required this.onRetry,
    required this.onClose,
  });

  final Quiz quiz;
  final QuizOutcome outcome;
  final int attemptsLeft;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final passed = outcome.passed;
    final tone = passed ? AppColors.emerald : AppColors.amber;
    final totalPoints = quiz.totalPoints;

    return Column(
      children: [
        Container(
          width: 108,
          height: 108,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                tone.withValues(alpha: 0.28),
                tone.withValues(alpha: 0.04),
              ],
            ),
            border: Border.all(color: tone.withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: tone.withValues(alpha: 0.3),
                blurRadius: 40,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            passed
                ? Icons.emoji_events_rounded
                : quiz.isOfficial
                ? Icons.refresh_rounded
                : Icons.check_circle_rounded,
            size: 48,
            color: tone,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.t('quizResultTitle'),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          quiz.isOfficial
              ? (passed ? l10n.t('quizPassed') : l10n.t('quizFailed'))
              : l10n.t('quizScore'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w900, height: 1.35),
        ),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: _ResultStat(
                  value: '${outcome.score}',
                  label: l10n.t('quizScore'),
                  color: AppColors.primaryBright,
                  suffix: ' / $totalPoints',
                ),
              ),
              Container(
                width: 1,
                height: 44,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              Expanded(
                child: _ResultStat(
                  value: '${outcome.correct}/${outcome.total}',
                  label: l10n.t('quizCorrect'),
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
        ),
        if (outcome.coupon != null) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: AppColors.emeraldGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.emerald.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.card_giftcard_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      l10n.t('quizCouponWon'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          outcome.coupon!.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                            fontFamily: 'SpaceGrotesk',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: outcome.coupon!.code),
                        );
                        showAppSnack(context, l10n.t('copied'));
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  '${outcome.coupon!.valueLabel} · ${l10n.t('myCoupons')}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            if (attemptsLeft > 0) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.t('quizRetry')),
                ),
              ),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: FilledButton.icon(
                onPressed: onClose,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(l10n.t('quizBack')),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.value,
    required this.label,
    required this.color,
    this.suffix = '',
  });

  final String value;
  final String label;
  final Color color;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: TextStyle(
                  color: color,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: suffix,
                style: const TextStyle(
                  color: AppColors.textFaint,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
