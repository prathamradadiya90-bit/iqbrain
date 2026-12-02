import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/brand_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';
import '../../cognitive_engine/domain/cognitive_field.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/question_canvas_screen.dart';

/// Clean, easy-to-read Progress screen without technical jargon.
class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  bool _showRadar = false;
  String _timeframe = 'Week';

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final theme = Theme.of(context);
    final overall = state.overallEstimate;
    final canShare = AdPolicyGuard.canAccessSocialFeatures(state.ageBand);

    final sorted = CognitiveField.values.toList()
      ..sort((a, b) => (state.fieldEstimates[b]?.thetaHat ?? 0)
          .compareTo(state.fieldEstimates[a]?.thetaHat ?? 0));
    final strongest = sorted.first;
    final opportunity = sorted.last;

    final now = DateTime.now();
    final cutoff = switch (_timeframe) {
      'Week' => now.subtract(const Duration(days: 7)),
      'Month' => now.subtract(const Duration(days: 30)),
      '3M' => now.subtract(const Duration(days: 90)),
      _ => null,
    };
    final visibleTrends = cutoff == null
        ? state.trendHistory
        : state.trendHistory
            .where((pt) => pt.recordedAt == null || !pt.recordedAt!.isBefore(cutoff))
            .toList();

    final levelCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Week', 'Month', '3M', 'All']
              .map((tf) => ChoiceChip(
                    label: Text(tf),
                    selected: _timeframe == tf,
                    onSelected: (_) => setState(() => _timeframe = tf),
                  ))
              .toList(),
        ),
        const SizedBox(height: 12),
        KnowSectionHeader(
          label: 'Your Level',
          trailing: Text(
            state.sessionsCompleted == 0
                ? 'Not started ($_timeframe)'
                : '${overall.rangeLow}–${overall.rangeHigh} ($_timeframe)',
            style: theme.textTheme.titleMedium?.copyWith(color: c.primary),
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
                        ? 'Finish 2 games in this timeframe ($_timeframe) to see your chart.'
                        : 'Finish 1 more game in $_timeframe to unlock your chart.',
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
        const SizedBox(height: 8),
        Text(
          BrandTokens.clinicalDisclaimer,
          style: theme.textTheme.bodyMedium,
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
              state.sessionsCompleted == 0
                  ? 'Play your first game on Home to start tracking your skills.'
                  : 'Strongest: ${strongest.title}. Good one to practice next: ${opportunity.title}.',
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
              ButtonSegment(value: false, label: Text('List')),
              ButtonSegment(value: true, label: Text('Chart')),
            ],
            selected: {_showRadar},
            onSelectionChanged: (sel) => setState(() => _showRadar = sel.first),
          ),
        ),
        const SizedBox(height: 12),
        if (_showRadar)
          KnowSurfaceCard(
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
        else
          KnowSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              children: [
                for (var i = 0; i < CognitiveField.values.length; i++) ...[
                  _FieldMasteryBar(
                    field: CognitiveField.values[i],
                    progress: state.fieldEstimates[CognitiveField.values[i]]
                            ?.normalizedProgress ??
                        0.5,
                    indexVal: state.fieldEstimates[CognitiveField.values[i]]
                            ?.practiceIndex ??
                        100,
                  ),
                  if (i < CognitiveField.values.length - 1)
                    const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );

    final badgesSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Badges'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < state.achievements.length; i++) ...[
                Builder(builder: (context) {
                  final a = state.achievements[i];
                  return ListTile(
                    leading: Icon(
                      a.unlocked
                          ? Icons.workspace_premium_rounded
                          : Icons.lock_outline_rounded,
                      size: 22,
                      color: a.unlocked ? c.amber : c.textSecondary,
                    ),
                    title: Text(a.title, style: theme.textTheme.titleMedium),
                    subtitle: Text(a.subtitle, style: theme.textTheme.bodyMedium),
                    trailing: Text(
                      a.unlocked ? 'Earned' : 'Locked',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: a.unlocked ? c.emerald : c.textSecondary,
                      ),
                    ),
                  );
                }),
                if (i < state.achievements.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );

    final mistakesButton = KnowPrimaryButton(
      label: 'Practice Mistakes (${state.mistakesQueue.length})',
      icon: Icons.refresh_rounded,
      onPressed: state.mistakesQueue.isEmpty
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'No mistakes to review yet — wrong answers show up here!',
                  ),
                ),
              );
            }
          : () {
              final reviewItems =
                  state.mistakesQueue.map((m) => m.item).toList();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuestionCanvasScreen(
                    items: reviewItems,
                    isBaseline: false,
                    countsAsTry: false,
                    isMistakeReview: true,
                    sessionTitle: 'Practice Mistakes',
                    untimed: true,
                  ),
                ),
              );
            },
    );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final pad = KnowLayout.pagePadding(w);
          final twoCol = w >= 860;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BrandTokens.maxDesktopContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('Your Progress',
                            style: theme.textTheme.headlineMedium),
                      ),
                      if (canShare)
                        IconButton.filledTonal(
                          tooltip: 'Share streak',
                          onPressed: () => _openShareCard(
                            context,
                            state.streakDays,
                            state.mysteryOutcomes,
                          ),
                          icon: const Icon(Icons.ios_share_rounded),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _StatStrip(
                    entries: [
                      (
                        label: 'Streak',
                        value: '${state.streakDays}d',
                        accent: c.amber,
                      ),
                      (
                        label: 'Games',
                        value: '${state.sessionsCompleted}',
                        accent: c.emerald,
                      ),
                      (
                        label: 'Mistakes',
                        value: '${state.mistakesQueue.length}',
                        accent: c.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  mistakesButton,
                  const SizedBox(height: 20),
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              levelCard,
                              const SizedBox(height: 16),
                              tipCard,
                              const SizedBox(height: 18),
                              badgesSection,
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(flex: 6, child: skillsSection),
                      ],
                    )
                  else ...[
                    levelCard,
                    const SizedBox(height: 14),
                    tipCard,
                    const SizedBox(height: 20),
                    skillsSection,
                    const SizedBox(height: 20),
                    badgesSection,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openShareCard(
    BuildContext context,
    int streakDays,
    List<bool> mysteryOutcomes,
  ) {
    final c = context.kc;
    final grid = mysteryOutcomes.isNotEmpty
        ? mysteryOutcomes
        : const [true, true, false, true, true, true, true, true];
    showKnowDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$streakDays-day streak!',
                    style: Theme.of(ctx).textTheme.headlineMedium),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: c.heroBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'KnowIQ?',
                        style: TextStyle(
                          color: c.heroForeground,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$streakDays',
                        style: TextStyle(
                          color: c.amber,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'days of brain puzzles',
                        style: TextStyle(
                          color: c.heroForeground,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: grid
                            .map(
                              (ok) => Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: ok ? c.emerald : c.amber,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text(BrandTokens.neutralDismissLabel),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        final squares =
                            grid.map((ok) => ok ? '🟩' : '🟨').join();
                        final shareSummary =
                            'KnowIQ? • $streakDays-day streak • $squares';
                        await Clipboard.setData(
                          ClipboardData(text: shareSummary),
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Copied to clipboard!'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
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

  const _FieldMasteryBar({
    required this.field,
    required this.progress,
    required this.indexVal,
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
                '$indexVal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: c.primary,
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
        size.height - ((v - minVal) / (maxVal - minVal)) * size.height;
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
