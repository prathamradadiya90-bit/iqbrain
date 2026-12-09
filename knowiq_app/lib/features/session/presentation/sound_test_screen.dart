import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sound_fx_service.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../cognitive_engine/domain/irt_engine.dart';

class _SoundQuestion {
  const _SoundQuestion({
    required this.category,
    required this.prompt,
    required this.tonesA,
    this.tonesB,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String category;
  final String prompt;
  final List<int> tonesA;
  final List<int>? tonesB;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Studio-grade Auditory & Acoustic IQ Challenge Screen:
/// Plays harmonic tone sequences, rhythmic cadences, and pitch comparisons
/// paired with an animated equalizer waveform visualizer.
class SoundTestScreen extends ConsumerStatefulWidget {
  const SoundTestScreen({super.key});

  @override
  ConsumerState<SoundTestScreen> createState() => _SoundTestScreenState();
}

class _SoundTestScreenState extends ConsumerState<SoundTestScreen>
    with SingleTickerProviderStateMixin {
  static const List<_SoundQuestion> _items = [
    _SoundQuestion(
      category: 'Acoustic Memory · Pitch Contour',
      prompt: 'Listen carefully to the 4-note melody. Which contour matches it?',
      tonesA: [1, 2, 4, 3],
      options: [
        'Low → Mid → Peak → High',
        'Peak → High → Mid → Low',
        'Low → Low → Peak → Low',
        'High → Mid → Low → Peak',
      ],
      correctIndex: 0,
      explanation: 'The notes climbed 1 → 2 → 4 (Peak) and stepped down slightly to 3.',
    ),
    _SoundQuestion(
      category: 'Acoustic Working Memory · Reverse Span',
      prompt: 'Listen to the 3 tones and select their REVERSE pitch order:',
      tonesA: [1, 3, 4],
      options: [
        'Peak → High → Low (4 · 3 · 1)',
        'Low → High → Peak (1 · 3 · 4)',
        'High → Low → Peak (3 · 1 · 4)',
        'Low → Peak → High (1 · 4 · 3)',
      ],
      correctIndex: 0,
      explanation: 'Forward playback was 1 → 3 → 4, so the reverse sequence is 4 → 3 → 1.',
    ),
    _SoundQuestion(
      category: 'Pitch Discrimination · Motif Comparison',
      prompt: 'Compare Motif A and Motif B. How does Motif B end compared to A?',
      tonesA: [2, 3, 2],
      tonesB: [2, 3, 4],
      options: [
        'Higher final tone (+2 steps)',
        'Identical final tone',
        'Lower final tone (-1 step)',
        'Muted ending',
      ],
      correctIndex: 0,
      explanation: 'Motif A resolved back down to 2, while Motif B ascended to 4.',
    ),
    _SoundQuestion(
      category: 'Harmonic Pattern Deduction',
      prompt: 'Hear the rising pulse pattern. Which tone completes the logical cadence?',
      tonesA: [1, 2, 1, 3, 1],
      options: [
        'Peak Tone (4) — alternating climb',
        'Low Tone (1) — flat repeat',
        'Drop Tone (0) — silent dip',
        'Unchanged Echo (2)',
      ],
      correctIndex: 0,
      explanation: 'Every alternate beat anchors at 1 while the upper note steps 2 → 3 → 4.',
    ),
    _SoundQuestion(
      category: 'Echo Recall · Symmetry',
      prompt: 'Identify the acoustic symmetry pattern of this chime sequence:',
      tonesA: [4, 2, 2, 4],
      options: [
        'Mirror Palindrome (High-Low-Low-High)',
        'Strictly Ascending Scale',
        'Strictly Descending Scale',
        'Repeating Doublet Only',
      ],
      correctIndex: 0,
      explanation: '4 → 2 mirrors cleanly back across 2 → 4.',
    ),
  ];

  late final AnimationController _waveCtrl;
  int _idx = 0;
  int? _selected;
  int _correct = 0;
  bool _playing = false;
  bool _checked = false;
  bool _done = false;
  int _playToken = 0;
  final Map<CognitiveField, List<ObservedResponse>> _results = {};

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _playCurrent(isB: false));
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  Future<void> _playCurrent({required bool isB}) async {
    if (!mounted) return;
    final token = ++_playToken;
    final item = _items[_idx];
    final seq = isB ? (item.tonesB ?? item.tonesA) : item.tonesA;
    final soundOn = ref.read(appControllerProvider).soundEnabled;
    setState(() => _playing = true);
    _waveCtrl.repeat();
    await SoundFxService.playToneSequence(seq, soundEnabled: soundOn);
    await Future<void>.delayed(Duration(milliseconds: 220 * seq.length));
    if (!mounted || token != _playToken) return;
    _waveCtrl.stop();
    setState(() => _playing = false);
  }

  void _checkOrAdvance() {
    if (_selected == null) return;
    final item = _items[_idx];
    final ctrl = ref.read(appControllerProvider.notifier);
    if (!_checked) {
      if (ref.read(appControllerProvider).tryEconomy.heartsRemaining <= 0) {
        return;
      }
      final ok = _selected == item.correctIndex;
      if (ok) {
        _correct++;
      } else {
        ctrl.loseHeartOnMistake();
      }
      _results.putIfAbsent(CognitiveField.workingMemory, () => []).add(
            ObservedResponse(irtA: 1.15, irtB: -0.2 + _idx * 0.25, isCorrect: ok),
          );
      unawaited(
        SoundFxService.playAnswerFeedback(
          isCorrect: ok,
          soundEnabled: ref.read(appControllerProvider).soundEnabled,
        ),
      );
      setState(() => _checked = true);
      return;
    }

    if (_idx < _items.length - 1) {
      if (ref.read(appControllerProvider).tryEconomy.heartsRemaining <= 0) {
        _playToken++;
        _waveCtrl.stop();
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _idx++;
        _selected = null;
        _checked = false;
      });
      _playCurrent(isB: false);
    } else {
      _playToken++;
      _waveCtrl.stop();
      ctrl.recordSessionCompletion(
        isBaseline: false,
        countsAsTry: false,
        isSoundChallenge: true,
        advancesPath: false,
        resultsByField: _results,
        missedItems: const [],
      );
      setState(() {
        _playing = false;
        _done = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final state = ref.watch(appControllerProvider);

    if (!_done &&
        !_checked &&
        _results.isEmpty &&
        state.tryEconomy.heartsRemaining <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sound Cognitive Suite')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: KnowSurfaceCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border_rounded, size: 56, color: c.danger),
                    const SizedBox(height: 12),
                    Text(
                      'Out of Hearts',
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You need at least 1 heart to begin a new Sound Challenge. Wait for heart regeneration or refill from Home.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: c.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    KnowPrimaryButton(
                      label: 'BACK TO DASHBOARD',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_done) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sound Cognitive Suite')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: KnowSurfaceCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.graphic_eq_rounded, size: 64, color: c.primary),
                    const SizedBox(height: 12),
                    Text('Sound IQ Suite Complete',
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Score: $_correct/${_items.length} · ${state.totalXp} XP · ❤️ ${state.tryEconomy.heartsRemaining}/5',
                      style: theme.textTheme.titleMedium?.copyWith(color: c.primary),
                    ),
                    const SizedBox(height: 18),
                    KnowPrimaryButton(
                      label: 'BACK TO DASHBOARD',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final item = _items[_idx];
    final isCorrect = _selected == item.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sound Cognitive Suite'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: Icon(Icons.favorite_rounded, color: c.danger, size: 16),
              label: Text('${state.tryEconomy.heartsRemaining}/5'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                KnowAnimatedProgressBar(
                  value: (_idx + 1) / _items.length,
                  height: 8,
                  color: c.primary,
                  backgroundColor: c.surfaceSubtle,
                ),
                const SizedBox(height: 14),
                Chip(label: Text(item.category)),
                const SizedBox(height: 10),
                Text(item.prompt, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 14),
                // Live Equalizer Studio Deck
                KnowSurfaceCard(
                  color: c.heroBackground,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 64,
                        child: AnimatedBuilder(
                          animation: _waveCtrl,
                          builder: (_, __) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var b = 0; b < 9; b++) ...[
                                Container(
                                  width: 10,
                                  height: _playing
                                      ? 18 +
                                          38 *
                                              (0.5 +
                                                  0.5 *
                                                      math.sin(_waveCtrl.value *
                                                              math.pi *
                                                              2 +
                                                          b * 0.8))
                                      : 14 + (b % 3) * 8.0,
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: _playing ? c.secondary : c.primarySoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (!state.soundEnabled) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: c.heroForeground.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Sound Effects are muted in Settings — visual beat bars will still animate.',
                            style: theme.textTheme.labelMedium?.copyWith(color: c.heroForeground),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _playCurrent(isB: false),
                            style: FilledButton.styleFrom(
                              backgroundColor: c.secondary,
                              foregroundColor: c.secondaryInk,
                            ),
                            icon: Icon(_playing
                                ? Icons.graphic_eq_rounded
                                : Icons.play_arrow_rounded),
                            label: Text(item.tonesB != null ? 'Play Motif A' : 'Play Sequence'),
                          ),
                          if (item.tonesB != null)
                            OutlinedButton.icon(
                              onPressed: () => _playCurrent(isB: true),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.heroForeground,
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text('Play Motif B'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (var oi = 0; oi < item.options.length; oi++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: KnowInteractiveSurface(
                      onTap: _checked ? null : () => setState(() => _selected = oi),
                      color: _selected == oi ? c.primarySoft : c.surface,
                      borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
                      border: Border.all(
                        color: _selected == oi ? c.primary : c.border,
                        width: _selected == oi ? 2 : 1,
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor:
                                _selected == oi ? c.primary : c.surfaceSubtle,
                            child: Text(
                              String.fromCharCode(65 + oi),
                              style: TextStyle(
                                color: _selected == oi
                                    ? Colors.white
                                    : c.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(item.options[oi],
                                style: theme.textTheme.titleMedium),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_checked)
                  KnowSurfaceCard(
                    color: isCorrect ? c.emeraldSoft : c.errorSoft,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      '${isCorrect ? "Spot on!" : "Not quite (-1 heart)."} ${item.explanation}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                KnowPrimaryButton(
                  label: _checked
                      ? (_idx < _items.length - 1 ? 'CONTINUE' : 'SEE SOUND RESULTS')
                      : 'CHECK',
                  onPressed: _selected == null ? null : _checkOrAdvance,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
