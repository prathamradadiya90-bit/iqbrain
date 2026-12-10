import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/constants/motion_tokens.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../../core/widgets/know_tab_scaffold.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';
import 'success_story.dart';

/// Clean, easy-to-read Progress screen without technical jargon.
class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  bool _showCharts = true;
  String _timeframe = 'Daily';

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final overall = state.overallEstimate;
    final lang = state.interfaceLang;
    final canShare = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);

    final sorted = CognitiveField.values.toList()
      ..sort((a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0)
          .compareTo(state.fieldEstimates[a]?.thetaHat ?? 0));
    final top3Performing = sorted.take(3).toList();
    // Top 3 improving: fields with highest growth headroom & active recent momentum
    final top3Improving = sorted.reversed.take(3).toList();
    final strongest = sorted.first;
    final opportunity = sorted.last;

    final now = DateTime.now();
    final cutoff = switch (_timeframe) {
      'Daily' => now.subtract(const Duration(days: 1)),
      'Weekly' => now.subtract(const Duration(days: 7)),
      'Monthly' => now.subtract(const Duration(days: 30)),
      _ => now.subtract(const Duration(days: 365)),
    };
    final visibleTrends = state.trendHistory
        .where((pt) => pt.recordedAt == null || !pt.recordedAt!.isBefore(cutoff))
        .toList();

    var totalAttempts = 0;
    var totalCorrect = 0;
    for (final w in state.recentWindows.values) {
      totalAttempts += w.length;
      totalCorrect += w.where((ok) => ok).length;
    }
    final accuracyLabel = totalAttempts == 0
        ? '—'
        : '${((totalCorrect / totalAttempts) * 100).round()}%';

    final periodSessions = switch (_timeframe) {
      'Daily' => state.sessionsCompletedToday,
      'Annual' => state.sessionsCompleted,
      _ => visibleTrends.isNotEmpty || state.sessionsCompleted == 0
          ? visibleTrends.length
          : state.sessionsCompleted,
    };
    final periodXp = state.totalXp;
    final tasksColLabel = switch (_timeframe) {
      'Daily' => 'Today Tasks',
      'Weekly' => '7d Sessions',
      'Monthly' => '30d Sessions',
      _ => 'Total Tasks',
    };

    final levelCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KnowSectionHeader(
          label: AppStrings.tr(lang, 'Growth Overview'),
          trailing: Text(
            state.sessionsCompleted == 0
                ? 'Ready'
                : 'Index ${overall.practiceIndex}',
            style: theme.textTheme.titleMedium?.copyWith(color: c.primary),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Daily', 'Weekly', 'Monthly', 'Annual']
              .map((tf) => ChoiceChip(
                    label: Text(AppStrings.tr(lang, tf)),
                    selected: _timeframe == tf,
                    onSelected: (_) => setState(() => _timeframe = tf),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              SizedBox(
                height: 112,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BarTrendPainter(
                    bars: [
                      for (var i = 0; i < 7; i++)
                        state.weekCompletion[i] ? 0.85 : 0.16,
                    ],
                    activeColor: c.primary,
                    mutedColor: c.surfaceSubtle,
                    labelColor: c.textSecondary,
                    labels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          tasksColLabel,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        KnowAnimatedCounter(
                          value: periodSessions,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: c.primary),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Total XP',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        KnowAnimatedCounter(
                          value: periodXp,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: c.amber),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          AppStrings.practiceAccuracyLabel(lang),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(accuracyLabel,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(color: c.emerald)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (visibleTrends.length < 2)
          KnowSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.timeline_rounded, color: c.primary, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    visibleTrends.isEmpty
                        ? 'Complete tasks in this $_timeframe window to chart your live curve.'
                        : 'Play 1 more task to plot your $_timeframe progress curve.',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          )
        else
          KnowSurfaceCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: _ConfidenceTrendPainter(
                  points: visibleTrends,
                  lineColor: c.primary,
                  gridColor: c.border,
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        // Top 3 Performing Fields
        KnowSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top 3 Performing Fields',
                  style: theme.textTheme.titleMedium?.copyWith(color: c.emerald)),
              const SizedBox(height: 8),
              for (var i = 0; i < top3Performing.length; i++) ...[
                Builder(builder: (_) {
                  final f = top3Performing[i];
                  final idx = state.fieldEstimates[f]?.practiceIndex ?? 100;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 15,
                      backgroundColor: c.emeraldSoft,
                      child: Text('#${i + 1}',
                          style: TextStyle(color: c.emerald, fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                    title: Text(f.shortName, style: theme.textTheme.titleSmall),
                    trailing: Text('Index $idx',
                        style: TextStyle(color: c.emerald, fontWeight: FontWeight.w800)),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Least-Practiced Skills (honest stored attempt counts & accuracy)
        KnowSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Skills Ready for Practice',
                  style: theme.textTheme.titleMedium?.copyWith(color: c.primary)),
              const SizedBox(height: 8),
              for (var i = 0; i < top3Improving.length; i++) ...[
                Builder(builder: (_) {
                  final f = top3Improving[i];
                  final attempts = state.fieldEstimates[f]?.attemptCount ?? 0;
                  final win = state.recentWindows[f] ?? const [];
                  final statusText = attempts == 0
                      ? 'Not tried yet'
                      : win.isEmpty
                          ? '$attempts Q practiced'
                          : '${((win.where((e) => e).length / win.length) * 100).round()}% ($attempts Q)';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 15,
                      backgroundColor: c.primarySoft,
                      child: Icon(f.icon, size: 16, color: c.primary),
                    ),
                    title: Text(f.shortName, style: theme.textTheme.titleSmall),
                    trailing: Text(statusText,
                        style: TextStyle(color: c.primary, fontWeight: FontWeight.w700)),
                  );
                }),
              ],
            ],
          ),
        ),
      ],
    );

    final tipCard = KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.tips_and_updates_outlined, color: c.emerald, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.sessionsCompleted == 0 || totalAttempts < 5
                  ? 'Play a few short sessions on Home to unlock meaningful practice insights.'
                  : 'Strongest recent skill: ${strongest.title}. Good one to practice next: ${opportunity.title}.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );

    final skillsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KnowSectionHeader(
          label: 'Skill Scores',
          trailing: SegmentedButton<bool>(
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
            ),
            segments: const [
              ButtonSegment(value: true, label: Text('Charts')),
              ButtonSegment(value: false, label: Text('List')),
            ],
            selected: {_showCharts},
            onSelectionChanged: (sel) => setState(() => _showCharts = sel.first),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: KnowMotionTokens.duration(context, KnowMotionTokens.card),
          switchInCurve: KnowMotionTokens.easeOut,
          child: _showCharts
              ? KnowSurfaceCard(
                  key: const ValueKey('growth_radar'),
                  child: SizedBox(
                    height: 270,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _Radar12Painter(
                        values: [
                          for (final f in CognitiveField.values)
                            state.fieldEstimates[f]?.normalizedProgress ?? 0.5,
                        ],
                        labels: [
                          for (final f in CognitiveField.values) f.shortName,
                        ],
                        primary: c.primary,
                        labelColor: c.textSecondary,
                      ),
                    ),
                  ),
                )
              : KnowSurfaceCard(
                  key: const ValueKey('growth_list'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Column(
                    children: [
                      for (var i = 0; i < CognitiveField.values.length; i++) ...[
                        Builder(builder: (_) {
                          final f = CognitiveField.values[i];
                          final est = state.fieldEstimates[f];
                          final tried = (est?.attemptCount ?? 0) > 0;
                          return _FieldMasteryBar(
                            field: f,
                            progress:
                                tried ? (est?.normalizedProgress ?? 0.5) : 0.0,
                            indexVal: est?.practiceIndex ?? 100,
                            tried: tried,
                          );
                        }),
                        if (i < CognitiveField.values.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );

    final mistakesButton = state.mistakesQueue.isEmpty
        ? null
        : KnowPrimaryButton(
            label: 'Review & Practice Mistakes (${state.mistakesQueue.length})',
            icon: Icons.refresh_rounded,
            onPressed: () {
              final missedOrig =
                  state.sortedMistakesByDue().map((m) => m.item).toList();
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (sheetCtx) => SafeArea(
                  child: DraggableScrollableSheet(
                    expand: false,
                    initialChildSize: 0.7,
                    maxChildSize: 0.9,
                    builder: (_, scrollCtrl) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Learning History & Explanations',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Review your missed exercises and explanations without altering past scores, then try fresh equivalent variations.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.separated(
                              controller: scrollCtrl,
                              itemCount: missedOrig.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final q = missedOrig[idx];
                                final ansLabel = q.options
                                    .where((o) => o.id == q.correctId)
                                    .map((o) => o.localizedLabel(lang))
                                    .firstOrNull;
                                return KnowSurfaceCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        q.field.localizedShortName(lang),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(color: c.primary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        q.localizedPrompt(lang),
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      if (ansLabel != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Answer: $ansLabel',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: c.emerald,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        q.localizedExplanation(lang),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          KnowPrimaryButton(
                            label: 'Practice Equivalent Questions',
                            icon: Icons.play_arrow_rounded,
                            onPressed: () {
                              Navigator.of(sheetCtx).pop();
                              final pairs = ref
                                  .read(itemRepositoryProvider)
                                  .buildEquivalentMistakeReview(
                                    missedOrig,
                                    sessionSeed:
                                        DateTime.now().millisecondsSinceEpoch,
                                  );
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => QuestionCanvasScreen(
                                    items: [
                                      for (final p in pairs) p.reviewItem,
                                    ],
                                    mistakeSourceParentIds: [
                                      for (final p in pairs)
                                        p.sourceParentBaseId,
                                    ],
                                    isBaseline: false,
                                    countsAsTry: false,
                                    isMistakeReview: true,
                                    sessionTitle: 'Equivalent Mistake Practice',
                                    untimed: true,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );

    return KnowEraTabScaffold(
      sessionsCompleted: state.sessionsCompleted,
      isDark: state.darkMode,
      childrenBuilder: (context, w, twoCol, chapter, unitAccent) {
        final progressHero = KnowEntrance(
          delayMs: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [unitAccent, const Color(0xFF1E0B5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          BrandTokens.betaScoreLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.secondaryInk,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (canShare)
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => showSuccessStory(
                          context,
                          state,
                          result: '${state.streakDays}-day streak',
                          activity: 'Consistency Milestone',
                        ),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.ios_share_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.tr(lang, 'Your Progress'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      state.ageTier.showIqEstimate
                          ? '${overall.betaStageLabel} (${overall.practiceIndex} ± ${overall.margin95})'
                          : overall.betaStageLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: c.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        final items = ref
                            .read(itemRepositoryProvider)
                            .buildStarterCheck(
                                sessionSeed:
                                    DateTime.now().millisecondsSinceEpoch);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuestionCanvasScreen(
                              items: items,
                              isBaseline: true,
                              countsAsTry: false,
                              sessionTitle: 'Monthly Check (18 items)',
                              untimed: true,
                            ),
                          ),
                        );
                      },
                      child: const Text('Monthly check'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  BrandTokens.clinicalDisclaimer,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );

        final shareBadgePreview = !canShare
            ? null
            : KnowInteractiveSurface(
                onTap: () => showSuccessStory(
                  context,
                  state,
                  result: state.streakDays > 0
                      ? '${state.streakDays}-day streak 🔥'
                      : '${state.totalXp} XP Earned ⚡',
                  activity: 'Brain Training Milestone 🧠',
                ),
                color: const Color(0xFF1E0B5C),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: c.secondary.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const KnowLogo(
                          size: 32,
                          variant: KnowLogoVariant.iconOnly,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'KnowIQ? 🧠 · Share Badge',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.secondary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.ios_share_rounded,
                                  size: 13, color: c.secondaryInk),
                              const SizedBox(width: 4),
                              Text(
                                'Share',
                                style: TextStyle(
                                  color: c.secondaryInk,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '🔥 ${state.streakDays}d Streak   ·   ⚡ ${state.totalXp} XP   ·   🏆 Lv.${state.currentLevel}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: c.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '✨ Trained with KnowIQ? · Daily Brain Training — tap to share on social media!',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFC5B9EC),
                      ),
                    ),
                  ],
                ),
              );

        return [
          progressHero,
          const SizedBox(height: 14),
          KnowEntrance(
            delayMs: 40,
            child: _StatStrip(
              entries: [
                (
                  label: AppStrings.tr(lang, 'Streak'),
                  value: '${state.streakDays}d',
                  accent: c.amber,
                ),
                (
                  label: AppStrings.tr(lang, 'Games'),
                  value: '${state.sessionsCompleted}',
                  accent: c.emerald,
                ),
                (
                  label: AppStrings.tr(lang, 'Fields Tried'),
                  value: '${state.exploredSkillCount}/9',
                  accent: c.primary,
                ),
              ],
            ),
          ),
          if (state.tryEconomy.isPremium) ...[
            const SizedBox(height: 12),
            KnowSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Plus Deep Cognitive Stats',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Memory Avg: ${(((state.fieldEstimates[CognitiveField.workingMemory]?.practiceIndex ?? 100) + (state.fieldEstimates[CognitiveField.longTermRetrieval]?.practiceIndex ?? 100)) ~/ 2)}  ·  Logic Avg: ${(((state.fieldEstimates[CognitiveField.fluidReasoning]?.practiceIndex ?? 100) + (state.fieldEstimates[CognitiveField.logicalAbstract]?.practiceIndex ?? 100)) ~/ 2)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: c.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (mistakesButton != null) ...[
            const SizedBox(height: 14),
            mistakesButton,
          ],
          const SizedBox(height: 18),
          if (twoCol)
            KnowEntrance(
              delayMs: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        skillsSection,
                        if (shareBadgePreview != null) ...[
                          const SizedBox(height: 16),
                          shareBadgePreview,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        levelCard,
                        const SizedBox(height: 16),
                        tipCard,
                      ],
                    ),
                  ),
                ],
              ),
            )
          else ...[
            KnowEntrance(delayMs: 80, child: skillsSection),
            const SizedBox(height: 18),
            KnowEntrance(delayMs: 120, child: levelCard),
            const SizedBox(height: 14),
            KnowEntrance(delayMs: 150, child: tipCard),
            if (shareBadgePreview != null) ...[
              const SizedBox(height: 18),
              KnowEntrance(delayMs: 180, child: shareBadgePreview),
            ],
          ],
        ];
      },
    );
  }
}

class _StatStrip extends StatelessWidget {
  final List<({String label, String value, Color accent})> entries;

  const _StatStrip({required this.entries});

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return KnowSurfaceCard(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                child: Column(
                  children: [
                    Text(
                      entries[i].value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: entries[i].accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entries[i].label,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            if (i < entries.length - 1)
              Container(width: 1, height: 56, color: c.border),
          ],
        ],
      ),
    );
  }
}

class _Radar12Painter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color primary;
  final Color labelColor;

  const _Radar12Painter({
    required this.values,
    required this.labels,
    required this.primary,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.min(cx, cy) * 0.63;
    final n = values.length;

    final gridPaint = Paint()
      ..color = primary.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final ring in [0.33, 0.66, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final pt = Offset(
          cx + math.cos(angle) * radius * ring,
          cy + math.sin(angle) * radius * ring,
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    final poly = Path();
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final outer = Offset(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      );
      canvas.drawLine(Offset(cx, cy), outer, gridPaint);

      final v = values[i].clamp(0.15, 1.0);
      final dataPt = Offset(
        cx + math.cos(angle) * radius * v,
        cy + math.sin(angle) * radius * v,
      );
      if (i == 0) {
        poly.moveTo(dataPt.dx, dataPt.dy);
      } else {
        poly.lineTo(dataPt.dx, dataPt.dy);
      }

      final lblPt = Offset(
        cx + math.cos(angle) * (radius + 24),
        cy + math.sin(angle) * (radius + 18),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lblPt.dx - tp.width / 2, lblPt.dy - tp.height / 2));
    }
    poly.close();

    canvas.drawPath(
      poly,
      Paint()
        ..color = primary.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      poly,
      Paint()
        ..color = primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _Radar12Painter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.primary != primary;
}

class _FieldMasteryBar extends StatelessWidget {
  final CognitiveField field;
  final double progress;
  final int indexVal;
  final bool tried;

  const _FieldMasteryBar({
    required this.field,
    required this.progress,
    required this.indexVal,
    required this.tried,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  field.title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              Text(
                tried ? '$indexVal pts' : 'Not tried',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tried ? c.primary : c.textSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: c.primarySoft,
              valueColor: AlwaysStoppedAnimation(c.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfidenceTrendPainter extends CustomPainter {
  final List<WeeklyPoint> points;
  final Color lineColor;
  final Color gridColor;

  const _ConfidenceTrendPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    const minVal = 75.0;
    const maxVal = 135.0;

    double mapY(double v) =>
        size.height -
        ((v.clamp(minVal, maxVal) - minVal) / (maxVal - minVal)) * size.height;
    double mapX(int idx) =>
        (idx / (points.length - 1)) * (size.width - 16) + 8;

    final baselineY = mapY(100.0);
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = gridColor
        ..strokeWidth = 1.0,
    );

    final upperPath = Path();
    final lowerPoints = <Offset>[];
    final linePath = Path();
    final dots = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = mapX(i);
      final p = points[i];
      final yMid = mapY(p.index.toDouble());
      final yHi = mapY((p.index + p.margin).toDouble());
      final yLo = mapY((p.index - p.margin).toDouble());
      dots.add(Offset(x, yMid));

      if (i == 0) {
        upperPath.moveTo(x, yHi);
        linePath.moveTo(x, yMid);
      } else {
        upperPath.lineTo(x, yHi);
        linePath.lineTo(x, yMid);
      }
      lowerPoints.add(Offset(x, yLo));
    }

    for (var i = lowerPoints.length - 1; i >= 0; i--) {
      upperPath.lineTo(lowerPoints[i].dx, lowerPoints[i].dy);
    }
    upperPath.close();

    canvas.drawPath(
      upperPath,
      Paint()
        ..color = lineColor.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final dotPaint = Paint()..color = lineColor;
    for (final pt in dots) {
      canvas.drawCircle(pt, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfidenceTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor;
}

class _BarTrendPainter extends CustomPainter {
  final List<double> bars;
  final List<String> labels;
  final Color activeColor;
  final Color mutedColor;
  final Color labelColor;

  const _BarTrendPainter({
    required this.bars,
    required this.labels,
    required this.activeColor,
    required this.mutedColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = bars.length;
    if (count == 0) return;
    final chartH = size.height - 22;
    final slotW = size.width / count;
    final barW = math.min(24.0, slotW * 0.46);

    for (var i = 0; i < count; i++) {
      final frac = bars[i].clamp(0.12, 1.0);
      final isActive = frac > 0.2;
      final cx = slotW * i + slotW / 2;

      final bgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barW / 2, 4, barW, chartH - 4),
        const Radius.circular(8),
      );
      canvas.drawRRect(bgRect, Paint()..color = mutedColor);

      final barH = (chartH - 4) * frac;
      final fgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barW / 2, chartH - barH, barW, barH),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        fgRect,
        Paint()
          ..color = isActive ? activeColor : activeColor.withValues(alpha: 0.22),
      );

      if (i < labels.length) {
        final tp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, chartH + 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarTrendPainter oldDelegate) =>
      oldDelegate.bars != bars || oldDelegate.activeColor != activeColor;
}
