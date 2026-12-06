import 'package:flutter/material.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../../coach_and_more/presentation/extra_screens.dart';
import '../../cognitive_engine/domain/curriculum_catalog.dart';
import '../../gamification/presentation/collection_screen.dart';
import '../../monetization/domain/ad_policy_guard.dart';
import '../../session/presentation/sound_test_screen.dart';

/// Left-edge Gamified Learning Drawer for the Home tab (opened via top-left ☰
/// or edge swipe), surfacing level, 24h test limit, hint tokens, quick jumps,
/// dark-mode toggle, collectibles, and help without cluttering the Home canvas.
class HomeSidebarDrawer extends StatelessWidget {
  final AppState state;
  final AppController controller;
  final ChapterThemeSpec chapter;
  final int activeUnitIdx;
  final int testsLeft24h;
  final VoidCallback onOpenChapterSwitcher;
  final VoidCallback onOpenPuzzles;

  const HomeSidebarDrawer({
    super.key,
    required this.state,
    required this.controller,
    required this.chapter,
    required this.activeUnitIdx,
    required this.testsLeft24h,
    required this.onOpenChapterSwitcher,
    required this.onOpenPuzzles,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final lang = state.interfaceLang;
    final unitTitle =
        CurriculumCatalog.unitsForChapter(chapter.chapterIndex)[
                (activeUnitIdx - 1).clamp(
                    0,
                    CurriculumCatalog.unitCountForChapter(
                            chapter.chapterIndex) -
                        1)]
            .title;
    final doneQuests = state.effectiveDailyQuests.where((q) => q.done).length;
    final unreadCount = state.notifications.where((n) => n.unread).length;

    Widget statPill(IconData icon, Color fg, String value, String label) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: c.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: c.textPrimary,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. User Profile Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [chapter.accentColor, const Color(0xFF1E0B5C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      KnowAvatar(
                        config: state.avatarConfig,
                        displayName: state.userName ?? 'Explorer',
                        photoBase64: state.activePhotoBase64,
                        size: 52,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.userName ?? 'KnowIQ? Explorer',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Lv.${state.currentLevel} · Ch.${chapter.chapterIndex} ${chapter.title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    unitTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  KnowAnimatedProgressBar(
                    value: state.levelProgress,
                    height: 6,
                    backgroundColor: Colors.white24,
                    color: c.secondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Compact Stats Row (XP, Streak, Hearts, Hints, 24h Tests)
            Row(
              children: [
                statPill(Icons.bolt_rounded, c.primary, '${state.totalXp}', 'XP'),
                const SizedBox(width: 6),
                statPill(Icons.local_fire_department_rounded, c.amber,
                    '${state.streakDays}d', 'Streak'),
                const SizedBox(width: 6),
                statPill(Icons.favorite_rounded, c.danger,
                    '${state.tryEconomy.heartsRemaining}/5', 'Hearts'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                statPill(Icons.tips_and_updates_rounded, c.amber,
                    '${state.hintTokens}', 'Hints'),
                const SizedBox(width: 6),
                statPill(
                    Icons.timer_outlined,
                    c.primary,
                    '$testsLeft24h/${TryEconomyState.maxTestsPer24Hours}',
                    '24h Tests'),
                const SizedBox(width: 6),
                statPill(Icons.auto_awesome_rounded, c.emerald,
                    '$doneQuests/3', 'Quests'),
              ],
            ),

            const SizedBox(height: 14),
            Text('EXPLORE & PRACTICE',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: c.textSecondary, letterSpacing: 0.7)),
            const SizedBox(height: 6),
            ListTile(
              leading: Icon(Icons.map_outlined, color: c.primary),
              title: const Text('Switch Chapter & Unit'),
              subtitle: Text('Ch.${chapter.chapterIndex} · Unit $activeUnitIdx'),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                onOpenChapterSwitcher();
              },
            ),
            ListTile(
              leading: Icon(Icons.extension_rounded, color: c.primary),
              title: const Text('Interactive Puzzle Studio'),
              subtitle: const Text('6 tactile modules'),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                onOpenPuzzles();
              },
            ),
            ListTile(
              leading: Icon(Icons.graphic_eq_rounded, color: c.primary),
              title: Text(AppStrings.tr(lang, 'Acoustic & Sound IQ Suite')),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  KnowPageRoute(builder: (_) => const SoundTestScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.military_tech_rounded, color: c.amber),
              title: const Text('Collectibles, Frames & Themes'),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  KnowPageRoute(builder: (_) => const CollectionScreen()),
                );
              },
            ),

            const Divider(height: 22),
            Text('UTILITIES & HELP',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: c.textSecondary, letterSpacing: 0.7)),
            const SizedBox(height: 6),
            SwitchListTile(
              secondary: Icon(
                state.darkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: c.textPrimary,
              ),
              title: Text(state.darkMode
                  ? AppStrings.themeLight(lang)
                  : AppStrings.themeDark(lang)),
              value: state.darkMode,
              dense: true,
              onChanged: (v) => controller.toggleDarkMode(v),
            ),
            ListTile(
              leading: Icon(Icons.notifications_outlined, color: c.textPrimary),
              title: const Text('Notifications'),
              trailing: unreadCount > 0
                  ? Badge(label: Text('$unreadCount'))
                  : null,
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  KnowPageRoute(
                      builder: (_) => const NotificationsCenterScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.live_help_outlined, color: c.primary),
              title: Text(AppStrings.askQuestion(lang)),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  KnowPageRoute(builder: (_) => const HelpDeskScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.explore_outlined, color: c.orchid),
              title: Text(AppStrings.tr(lang, 'How KnowIQ? works')),
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.of(context).pop();
                showKnowGuideSheet(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
