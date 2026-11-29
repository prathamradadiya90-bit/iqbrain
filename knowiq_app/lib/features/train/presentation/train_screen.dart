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
import '../../session/presentation/question_canvas_screen.dart';

enum _SkillFilter { all, reasoning, memory, spatialSpeed, verbalAudio }

/// Responsive Train Library with live search, category filters, and 1/2/3-col grid.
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
          CognitiveField.logicalReasoning,
          CognitiveField.numericalReasoning,
          CognitiveField.patternRecognition,
          CognitiveField.fluidAbstract,
        ],
      _SkillFilter.memory => const [
          CognitiveField.workingMemory,
          CognitiveField.shortTermMemory,
          CognitiveField.longTermRetrieval,
        ],
      _SkillFilter.spatialSpeed => const [
          CognitiveField.visualSpatial,
          CognitiveField.processingSpeed,
        ],
      _SkillFilter.verbalAudio => const [
          CognitiveField.verbalComprehension,
          CognitiveField.crystallizedKnowledge,
          CognitiveField.auditoryProcessing,
        ],
    };

    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return base;
    return base
        .where((f) =>
            f.title.toLowerCase().contains(q) ||
            f.summary.toLowerCase().contains(q) ||
            f.chcMapping.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final allowSocial = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);
    final fields = _filteredFields;

    return SafeArea(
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
                  Text('12 Cognitive Fields',
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Search, filter by domain, or launch any 2-minute practice set.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search skills (e.g. memory, spatial)...',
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
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in const [
                        (_SkillFilter.all, 'All 12'),
                        (_SkillFilter.reasoning, 'Reasoning'),
                        (_SkillFilter.memory, 'Memory'),
                        (_SkillFilter.spatialSpeed, 'Spatial & Speed'),
                        (_SkillFilter.verbalAudio, 'Verbal & Audio'),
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
                  KnowSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          state.effectiveTimedMode
                              ? Icons.timer_outlined
                              : Icons.self_improvement_rounded,
                          color: state.effectiveTimedMode ? c.amber : c.emerald,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.effectiveTimedMode
                                    ? 'Gentle Pacing: 25s guide active'
                                    : 'Session Pacing: Untimed & Calm',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                (state.comfortMode ||
                                        state.ageBand.isChildOrUnknown)
                                    ? 'Locked untimed for Comfort 50+ and youth protection'
                                    : 'Optional calm 25s cue per puzzle with zero time penalties',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: state.effectiveTimedMode,
                          onChanged: (state.comfortMode ||
                                  state.ageBand.isChildOrUnknown)
                              ? null
                              : (v) => ref
                                  .read(appControllerProvider.notifier)
                                  .toggleTimedChallenge(v),
                        ),
                      ],
                    ),
                  ),
                  if (allowSocial) ...[
                    const SizedBox(height: 14),
                    KnowSurfaceCard(
                      color: c.primarySoft,
                      padding: const EdgeInsets.all(14),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Invite-Code Friend Challenges (13+)',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Private equivalent-task challenges with zero open chat.',
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () =>
                                _openChallengeDialog(context, ref, state),
                            child: const Text('Challenge'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (fields.isEmpty)
                    KnowSurfaceCard(
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 36, color: c.textSecondary),
                          const SizedBox(height: 8),
                          Text('No matching cognitive fields',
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
                            child: const Text('Reset filters'),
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
        title: const Text('Seeded Friend Challenge (13+)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your shareable daily seed: $myCode'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: myCode));
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Copied $myCode to clipboard.')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy challenge code'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: "Enter a friend's seed code",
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
            onPressed: state.tryEconomy.canStartSession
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
                        );
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuestionCanvasScreen(
                          items: items,
                          isBaseline: false,
                          sessionTitle: 'Challenge ($raw)',
                          untimed: !state.effectiveTimedMode,
                        ),
                      ),
                    );
                  }
                : null,
            child: const Text('Play Seed'),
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
        CognitiveField.logicalReasoning => Icons.account_tree_outlined,
        CognitiveField.numericalReasoning => Icons.calculate_outlined,
        CognitiveField.patternRecognition => Icons.grid_view_rounded,
        CognitiveField.fluidAbstract => Icons.auto_awesome_mosaic_outlined,
        CognitiveField.workingMemory => Icons.psychology_alt_outlined,
        CognitiveField.shortTermMemory => Icons.bolt_outlined,
        CognitiveField.longTermRetrieval => Icons.history_edu_outlined,
        CognitiveField.visualSpatial => Icons.view_in_ar_outlined,
        CognitiveField.verbalComprehension => Icons.menu_book_outlined,
        CognitiveField.crystallizedKnowledge => Icons.public_outlined,
        CognitiveField.processingSpeed => Icons.speed_rounded,
        CognitiveField.auditoryProcessing => Icons.graphic_eq_rounded,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final tier = state.fieldTiers[field] ?? 2;
    final estimate = state.fieldEstimates[field];
    final theme = Theme.of(context);

    return KnowSurfaceCard(
      padding: const EdgeInsets.all(16),
      tooltip: 'Practice ${field.title}',
      onTap: state.tryEconomy.canStartSession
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(BrandTokens.radiusSm),
                ),
                child: Icon(_iconFor(field), size: 19, color: c.primary),
              ),
              const SizedBox(height: 6),
              Text(
                field.id.toString().padLeft(2, '0'),
                style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(field.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  field.summary,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        'Tier $tier/5',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c.primary,
                        ),
                      ),
                    ),
                    Text(
                      'Index ${estimate?.practiceIndex ?? 100}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.emerald,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textSecondary),
        ],
      ),
    );
  }
}
