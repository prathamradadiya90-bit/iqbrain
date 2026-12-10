import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/seeded_rng.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../puzzles/presentation/tactile_puzzle_board.dart';
import '../../session/presentation/question_canvas_screen.dart';

enum _SkillFilter { all, reasoning, memory, spatialSpeed, verbalAudio }

/// Clean, easy-to-browse Skills screen for picking any brain game.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  _SkillFilter _filter = _SkillFilter.all;
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CognitiveField> get _filteredFields {
    final base = switch (_filter) {
      _SkillFilter.all => CognitiveField.values,
      _SkillFilter.reasoning => const [
          CognitiveField.fluidReasoning,
          CognitiveField.quantitativeReasoning,
          CognitiveField.logicalAbstract,
        ],
      _SkillFilter.memory => const [
          CognitiveField.workingMemory,
          CognitiveField.longTermRetrieval,
        ],
      _SkillFilter.spatialSpeed => const [
          CognitiveField.visualSpatial,
          CognitiveField.processingSpeed,
        ],
      _SkillFilter.verbalAudio => const [
          CognitiveField.verbalComprehension,
          CognitiveField.crystallizedKnowledge,
        ],
    };

    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return base;
    return base
        .where((f) =>
            f.title.toLowerCase().contains(q) ||
            f.summary.toLowerCase().contains(q) ||
            f.shortName.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final allowSocial = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);
    final fields = _filteredFields;
    final timerLocked = state.comfortMode || state.ageBand.isChildOrUnknown;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: canPop ? AppBar(title: const Text('Practice Centre (9 Fields)')) : null,
      body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final pad = KnowLayout.pagePadding(w);
          final cols = w >= 1040 ? 3 : (w >= 640 ? 2 : 1);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BrandTokens.maxDesktopContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  Text('Pick a Skill', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Tap any card below to play a quick round.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search skills...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in const [
                        (_SkillFilter.all, 'All'),
                        (_SkillFilter.reasoning, 'Logic & Math'),
                        (_SkillFilter.memory, 'Memory'),
                        (_SkillFilter.spatialSpeed, 'Shapes & Speed'),
                        (_SkillFilter.verbalAudio, 'Words & Sound'),
                      ])
                        ChoiceChip(
                          label: Text(entry.$2),
                          selected: _filter == entry.$1,
                          onSelected: (_) =>
                              setState(() => _filter = entry.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (_) {
                      final timerCard = KnowSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              state.effectiveTimedMode
                                  ? Icons.timer_outlined
                                  : Icons.self_improvement_rounded,
                              color: state.effectiveTimedMode
                                  ? c.amber
                                  : c.emerald,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.effectiveTimedMode
                                        ? '25-second timer: On'
                                        : '25-second timer: Off',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    timerLocked
                                        ? 'Off for Kid and Big Text modes'
                                        : (state.effectiveTimedMode
                                            ? '25s limit per puzzle'
                                            : 'No timer — go at your own pace'),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: state.effectiveTimedMode,
                              onChanged: timerLocked
                                  ? null
                                  : (v) => ref
                                      .read(appControllerProvider.notifier)
                                      .toggleTimedChallenge(v),
                            ),
                          ],
                        ),
                      );

                      final friendCard = !allowSocial
                          ? null
                          : KnowSurfaceCard(
                              color: c.primarySoft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: c.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.group_rounded,
                                        color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Play with a friend',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        Text(
                                          'Share a daily puzzle code',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: () => _openChallengeDialog(
                                        context, ref, state),
                                    child: const Text('Play'),
                                  ),
                                ],
                              ),
                            );

                      final puzzleCard = KnowSurfaceCard(
                        onTap: state.isChildDailyCapReached
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TactilePuzzleStudioScreen(
                                      soundEnabled: state.soundEnabled,
                                      celebrationsEnabled:
                                          state.celebrationEffectsEnabled,
                                      onSolved: (spec) => ref
                                          .read(appControllerProvider.notifier)
                                          .recordInteractivePuzzleSolved(spec),
                                    ),
                                  ),
                                ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.extension_rounded,
                                  color: c.primary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Interactive Tactile Puzzles',
                                      style: theme.textTheme.titleMedium),
                                  Text(
                                    '6 solvable hands-on modules (Tiles, Circuit, Scale, Fold, Route, Dial)',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: c.textSecondary),
                          ],
                        ),
                      );

                      if (w >= 760 && friendCard != null) {
                        return Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: timerCard),
                                  const SizedBox(width: 12),
                                  Expanded(child: friendCard),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            puzzleCard,
                          ],
                        );
                      }
                      return Column(
                        children: [
                          timerCard,
                          const SizedBox(height: 10),
                          puzzleCard,
                          if (friendCard != null) ...[
                            const SizedBox(height: 10),
                            friendCard,
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  if (fields.isEmpty)
                    KnowSurfaceCard(
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 36, color: c.textSecondary),
                          const SizedBox(height: 8),
                          Text('No skills found',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _filter = _SkillFilter.all;
                                _searchQuery = '';
                              });
                            },
                            child: const Text('Show all skills'),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (_, box) {
                        const spacing = 12.0;
                        final itemWidth =
                            (box.maxWidth - spacing * (cols - 1)) / cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final field in fields)
                              SizedBox(
                                width: itemWidth,
                                child: _FieldLibraryCard(field: field),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Future<void> _openChallengeDialog(
    BuildContext context,
    WidgetRef ref,
    AppState state,
  ) async {
    final now = DateTime.now();
    final myCode =
        'KNQ-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final codeCtrl = TextEditingController();

    await showKnowDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Play with a friend'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your code today: $myCode'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: myCode));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied $myCode')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy code'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: "Or enter a friend's code",
                hintText: 'e.g. KNQ-20261129',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(BrandTokens.neutralDismissLabel),
          ),
          FilledButton(
            onPressed: state.tryEconomy.canStartSession &&
                    !state.isChildDailyCapReached
                ? () {
                    final raw = codeCtrl.text.trim().isEmpty
                        ? myCode
                        : codeCtrl.text.trim();
                    final seed = SeededRng.hashSeed(raw);
                    final fields = state.todayFields(now);
                    final items = ref
                        .read(itemRepositoryProvider)
                        .buildDailyWorkout(
                          todayFields: fields,
                          fieldTiers: state.fieldTiers,
                          exposureHistory: const {},
                          now: now,
                          sessionSeed: seed,
                          targetCount: 7,
                        );
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuestionCanvasScreen(
                          items: items.take(7).toList(),
                          isBaseline: false,
                          duelOpponentName: raw == myCode
                              ? 'Daily Challenge'
                              : 'Friend ($raw)',
                          duelSeed: seed,
                          duelTargetScore: 5,
                          sessionTitle: 'Friend Game · $raw',
                          untimed: !state.effectiveTimedMode,
                        ),
                      ),
                    );
                  }
                : null,
            child: const Text('Play'),
          ),
        ],
      ),
    );
    codeCtrl.dispose();
  }
}

class _FieldLibraryCard extends ConsumerWidget {
  final CognitiveField field;
  const _FieldLibraryCard({required this.field});

  IconData _iconFor(CognitiveField f) => switch (f) {
        CognitiveField.verbalComprehension => Icons.menu_book_outlined,
        CognitiveField.fluidReasoning => Icons.grid_view_rounded,
        CognitiveField.workingMemory => Icons.psychology_alt_outlined,
        CognitiveField.processingSpeed => Icons.speed_rounded,
        CognitiveField.visualSpatial => Icons.view_in_ar_outlined,
        CognitiveField.quantitativeReasoning => Icons.calculate_outlined,
        CognitiveField.crystallizedKnowledge => Icons.public_outlined,
        CognitiveField.longTermRetrieval => Icons.history_edu_outlined,
        CognitiveField.logicalAbstract => Icons.account_tree_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final tier = state.fieldTiers[field] ?? 2;
    final isRecommended = state.recommendedField == field;
    final theme = Theme.of(context);

    return KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      tooltip: 'Practice ${field.title}',
      onTap: state.tryEconomy.canStartSession && !state.isChildDailyCapReached
          ? () {
              final seed = SeededRng.hashSeed(
                'field_${field.id}_${DateTime.now().millisecondsSinceEpoch}',
              );
              final items = ref.read(itemRepositoryProvider).getItemsForField(
                    field: field,
                    targetTier: tier,
                    sessionSeed: seed,
                  );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuestionCanvasScreen(
                    items: items,
                    isBaseline: false,
                    sessionTitle: field.title,
                    untimed: !state.effectiveTimedMode,
                  ),
                ),
              );
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                ),
                child: Icon(_iconFor(field), size: 21, color: c.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  field.title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: '${field.title} details',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SkillDetailScreen(
                        field: field,
                        icon: _iconFor(field),
                      ),
                    ),
                  );
                },
                icon: Icon(Icons.info_outline_rounded,
                    color: c.textSecondary, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            field.summary,
            style: theme.textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Difficulty $tier/3',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    if (isRecommended)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.emeraldSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Picked for you',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.emerald,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Play',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward_rounded,
                      color: c.primary, size: 16),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Detailed view for an individual cognitive practice field.
class SkillDetailScreen extends ConsumerWidget {
  final CognitiveField field;
  final IconData icon;

  const SkillDetailScreen({
    super.key,
    required this.field,
    required this.icon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final tier = state.fieldTiers[field] ?? 2;
    final est = state.fieldEstimates[field];
    final window = state.recentWindows[field] ?? const <bool>[];
    final accuracy = window.isEmpty
        ? null
        : ((window.where((ok) => ok).length / window.length) * 100).round();
    final theme = Theme.of(context);
    final previewItems = ref.read(itemRepositoryProvider).getItemsForField(
          field: field,
          targetTier: tier,
          sessionSeed: 1,
        );
    final puzzleCount = previewItems.length;

    return Scaffold(
      appBar: AppBar(title: Text(field.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              KnowSurfaceCard(
                color: c.primarySoft,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(field.chcMapping,
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: c.primary)),
                          const SizedBox(height: 2),
                          Text(field.title, style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(field.summary, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: KnowSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Practice Level',
                              style: theme.textTheme.labelSmall),
                          const SizedBox(height: 4),
                          Text('Tier $tier / 3',
                              style: theme.textTheme.titleLarge),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KnowSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recent Accuracy',
                              style: theme.textTheme.labelSmall),
                          const SizedBox(height: 4),
                          Text(
                            accuracy == null ? 'Not yet tried' : '$accuracy%',
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              KnowSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Activity Summary', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Completed items: ${est?.attemptCount ?? 0} · Recommended next set: $puzzleCount adaptive ${puzzleCount == 1 ? 'puzzle' : 'puzzles'} (~1–2 min).',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: state.tryEconomy.canStartSession &&
                        !state.isChildDailyCapReached
                    ? () {
                        final seed = SeededRng.hashSeed(
                          'detail_${field.id}_${DateTime.now().millisecondsSinceEpoch}',
                        );
                        final items = ref
                            .read(itemRepositoryProvider)
                            .getItemsForField(
                              field: field,
                              targetTier: tier,
                              sessionSeed: seed,
                            );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => QuestionCanvasScreen(
                              items: items,
                              isBaseline: false,
                              sessionTitle: field.title,
                              untimed: !state.effectiveTimedMode,
                            ),
                          ),
                        );
                      }
                    : null,
                child: Text('Start $puzzleCount-Puzzle Practice'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
