import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../app_state/app_controller.dart';

/// Head-to-Head Friend Mini-Duel Comparison Screen showing both players,
/// equipped Avatar Frames, accuracy, ties/wins with supportive language,
/// Cheer action, and Rematch launcher.
class DuelComparisonScreen extends ConsumerWidget {
  final FriendDuelRecord duel;
  final VoidCallback onRematch;

  const DuelComparisonScreen({
    super.key,
    required this.duel,
    required this.onRematch,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.kc;
    final theme = Theme.of(context);
    final state = ref.watch(appControllerProvider);

    final myPct = duel.totalQuestions <= 0
        ? 0
        : ((duel.myScore / duel.totalQuestions) * 100).round();
    final oppPct = duel.totalQuestions <= 0
        ? 0
        : ((duel.friendScore / duel.totalQuestions) * 100).round();
    final headline = duel.isWin
        ? 'Great Challenge!'
        : (duel.isTie ? 'Balanced Match!' : 'Excellent Effort!');
    final subline = duel.isWin
        ? 'You edged ahead on identical 7-question rules.'
        : (duel.isTie
            ? 'Dead heat on the same 7 questions — ready for a rematch?'
            : 'Both minds grew sharper — your next improvement awaits.');

    return Scaffold(
      appBar: AppBar(title: const Text('Head-to-Head Duel')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            KnowSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    duel.isWin
                        ? Icons.emoji_events_rounded
                        : Icons.handshake_rounded,
                    size: 40,
                    color: duel.isWin ? c.amber : c.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(headline, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    subline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            KnowAvatar(
                              config: state.avatarConfig,
                              displayName: state.userName ?? 'You',
                              photoBase64: state.activePhotoBase64,
                              size: 56,
                            ),
                            const SizedBox(height: 8),
                            Text(state.userName ?? 'You',
                                style: theme.textTheme.titleMedium),
                            Text(
                              '${duel.myScore}/${duel.totalQuestions} ($myPct%)',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: c.primary,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'VS',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: c.textSecondary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            KnowAvatar(
                              config: const KnowAvatarConfig(photoTintIndex: 2),
                              displayName: duel.opponentName,
                              size: 56,
                            ),
                            const SizedBox(height: 8),
                            Text(duel.opponentName,
                                style: theme.textTheme.titleMedium),
                            Text(
                              '${duel.friendScore}/${duel.totalQuestions} ($oppPct%)',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: c.amber,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  KnowPrimaryButton(
                    label: 'Play Equivalent Rematch (New 7Q Seed)',
                    icon: Icons.bolt_rounded,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onRematch();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
