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

/// Responsive Growth & Analytics Studio adapting from 320px mobile to 1920px desktop.
class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  bool _showRadar = false;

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

    final trendSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KnowSectionHeader(
          label: 'Measured Index Trajectory',
          trailing: Text(
            state.sessionsCompleted == 0
                ? 'Awaiting data'
                : '${overall.rangeLow}–${overall.rangeHigh}',
            style: theme.textTheme.titleMedium?.copyWith(color: c.primary),
          ),
        ),
        const SizedBox(height: 12),
        if (state.trendHistory.length < 2)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Icon(Icons.timeline_rounded, color: c.textSecondary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.trendHistory.isEmpty
                        ? 'Complete 2 sessions to plot your real practice range over time.'
                        : 'Recorded 1 session (${state.trendHistory.first.index}). Complete 1 more to plot progression.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else ...[
          KnowSurfaceCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 148,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _ConfidenceTrendPainter(
                      points: state.trendHistory,
                      lineColor: c.primary,
                      gridColor: c.border,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Shaded band indicates 95% confidence interval across completed sessions.',
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          BrandTokens.clinicalDisclaimer,
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );

    final insightStrip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(BrandTokens.radiusMd),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: 40,
            decoration: BoxDecoration(
              color: c.emerald,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Practice Insight', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  state.sessionsCompleted == 0
                      ? 'All 12 cognitive domains start uncalibrated. Try your daily workout or baseline check.'
                      : 'Strongest signal: ${strongest.title}. Recommended next focus: ${opportunity.title}.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final skillsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KnowSectionHeader(
          label: 'All 12 Cognitive Skills',
          trailing: SegmentedButton<bool>(
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
            ),
            segments: const [
              ButtonSegment(value: false, label: Text('Bars')),
              ButtonSegment(value: true, label: Text('Radar')),
            ],
            selected: {_showRadar},
            onSelectionChanged: (sel) => setState(() => _showRadar = sel.first),
          ),
        ),
        const SizedBox(height: 12),
        if (_showRadar)
          KnowSurfaceCard(
            child: SizedBox(
              height: 260,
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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

    final milestonesSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KnowSectionHeader(label: 'Milestones'),
        const SizedBox(height: 10),
        KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < state.achievements.length; i++) ...[
                Builder(builder: (context) {
                  final a = state.achievements[i];
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      a.unlocked
                          ? Icons.workspace_premium_rounded
                          : Icons.lock_outline_rounded,
                      size: 19,
                      color: a.unlocked ? c.amber : c.textSecondary,
                    ),
                    title: Text(a.title, style: theme.textTheme.titleMedium),
                    subtitle: Text(a.subtitle, style: theme.textTheme.bodyMedium),
                    trailing: Text(
                      a.unlocked ? 'Unlocked' : 'Locked',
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
      label: 'Review my mistakes (${state.mistakesQueue.length} queued)',
      icon: Icons.menu_book_rounded,
      onPressed: state.mistakesQueue.isEmpty
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'No mistakes queued yet — missed items appear here for 1/3/7-day review.',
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
                    sessionTitle: 'Mistakes Notebook',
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
                        child: Text('Your growth',
                            style: theme.textTheme.headlineMedium),
                      ),
                      if (canShare)
                        IconButton.filledTonal(
                          tooltip: 'Share streak card',
                          onPressed: () => _openShareCard(
                            context,
                            state.streakDays,
                            state.mysteryOutcomes,
                          ),
                          icon: const Icon(Icons.ios_share_rounded),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _KpiLedgerStrip(
                    entries: [
                      (
                        label: 'Practice Range',
                        value: '${overall.rangeLow}–${overall.rangeHigh}',
                        accent: c.primary,
                      ),
                      (
                        label: 'Active Streak',
                        value: '${state.streakDays}d',
                        accent: c.amber,
                      ),
                      (
                        label: 'Sessions Done',
                        value: '${state.sessionsCompleted}',
                        accent: c.emerald,
                      ),
                      (
                        label: 'Mistakes Due',
                        value: '${state.mistakesQueue.length}',
                        accent: c.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (twoCol)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              trendSection,
                              const SizedBox(height: 16),
                              insightStrip,
                              const SizedBox(height: 18),
                              milestonesSection,
                              const SizedBox(height: 16),
                              mistakesButton,
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(flex: 6, child: skillsSection),
                      ],
                    )
                  else ...[
                    trendSection,
                    const SizedBox(height: 14),
                    insightStrip,
                    const SizedBox(height: 18),
                    skillsSection,
                    const SizedBox(height: 18),
                    milestonesSection,
                    const SizedBox(height: 16),
                    mistakesButton,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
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
                        'days of brain practice',
                        style: TextStyle(color: c.heroForeground),
                      ),
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 12),
                      Text(
                        'No answers, name, or age shown',
                        style: TextStyle(
                          color: c.heroForeground.withValues(alpha: 0.72),
                          fontSize: 12,
                        ),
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
                        final squares = grid
                            .map((ok) => ok ? '🟩' : '🟨')
                            .join();
                        final shareSummary =
                            'KnowIQ? • $streakDays-day streak • $squares (No personal info shared)';
                        await Clipboard.setData(
                          ClipboardData(text: shareSummary),
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Privacy-safe Share Card summary copied to clipboard!',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy Summary'),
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

class _KpiLedgerStrip extends StatelessWidget {
  final List<({String label, String value, Color accent})> entries;

  const _KpiLedgerStrip({required this.entries});

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (_, box) {
        final compact = box.maxWidth < 520;
        if (compact) {
          return KnowSurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _cell(entries[0], theme, c)),
                    Container(width: 1, height: 62, color: c.border),
                    Expanded(child: _cell(entries[1], theme, c)),
                  ],
                ),
                const Divider(height: 1),
                Row(
                  children: [
                    Expanded(child: _cell(entries[2], theme, c)),
                    Container(width: 1, height: 62, color: c.border),
                    Expanded(child: _cell(entries[3], theme, c)),
                  ],
                ),
              ],
            ),
          );
        }
        return KnowSurfaceCard(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                Expanded(child: _cell(entries[i], theme, c)),
                if (i < entries.length - 1)
                  Container(width: 1, height: 64, color: c.border),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _cell(
    ({String label, String value, Color accent}) entry,
    ThemeData theme,
    KnowColors c,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.label,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(
            entry.value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: entry.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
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
    final radius = math.min(cx, cy) * 0.65;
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
        cx + math.cos(angle) * (radius + 22),
        cy + math.sin(angle) * (radius + 16),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 10.5,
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
    return KnowInteractiveSurface(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.transparent),
      color: Colors.transparent,
      hoverColor: c.surfaceSubtle,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
                '${field.title}: Practice Index $indexVal (${field.chcMapping})'),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(field.title,
                    style: Theme.of(context).textTheme.bodyLarge),
              ),
              Text(
                '$indexVal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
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

    // Precision baseline reference line at Index 100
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
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final dotPaint = Paint()..color = lineColor;
    for (final pt in dots) {
      canvas.drawCircle(pt, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfidenceTrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor;
}
