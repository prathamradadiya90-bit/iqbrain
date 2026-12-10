import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/theme/app_theme.dart';
import 'package:knowiq_app/core/utils/sound_fx_service.dart';
import 'package:knowiq_app/core/widgets/emoji_avatar_engine.dart';
import 'package:knowiq_app/core/widgets/emoji_avatar_studio_panel.dart';
import 'package:knowiq_app/core/widgets/know_brand_widgets.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/cognitive_field.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/curriculum_catalog.dart';
import 'package:knowiq_app/features/friends/presentation/friends_screen.dart';
import 'package:knowiq_app/features/gamification/domain/collectibles_catalog.dart';
import 'package:knowiq_app/features/gamification/domain/daily_quest_catalog.dart';
import 'package:knowiq_app/features/gamification/domain/reward_engine.dart';
import 'package:knowiq_app/features/gamification/presentation/collection_screen.dart';
import 'package:knowiq_app/features/gamification/presentation/mystery_chest_dialog.dart';
import 'package:knowiq_app/features/home/presentation/home_screen.dart';
import 'package:knowiq_app/features/home/presentation/home_sidebar_drawer.dart';
import 'package:knowiq_app/features/monetization/data/ad_consent_service.dart';
import 'package:knowiq_app/features/puzzles/domain/tactile_puzzle_engine.dart';
import 'package:knowiq_app/features/puzzles/presentation/tactile_puzzle_board.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('V2.0 Engagement Systems QA (Quests, Puzzles, Collectibles, Security)', () {
    test('DailyQuestCatalog defines >= 60 unique measurable templates and filters locked items', () {
      expect(DailyQuestCatalog.allTemplates.length, greaterThanOrEqualTo(60));
      final ids = DailyQuestCatalog.allTemplates.map((t) => t.id).toSet();
      expect(ids.length, DailyQuestCatalog.allTemplates.length);

      // Brand-new learner on Ch.1 with no mistakes must never get Ch.2 or revision quests
      final day1 = DailyQuestCatalog.generateForDay(
        dateStamp: '2026-12-06',
        currentChapter: 1,
        sessionsCompleted: 0,
        hasMistakesQueue: false,
      );
      expect(day1.length, 3);
      for (final q in day1) {
        expect(q.template.requiresChapter2, isFalse);
        expect(q.template.requiresMistakes, isFalse);
      }

      // Subsequent day avoids repeating yesterday's exact quest IDs
      final day2 = DailyQuestCatalog.generateForDay(
        dateStamp: '2026-12-07',
        currentChapter: 1,
        sessionsCompleted: 0,
        hasMistakesQueue: false,
        previousDayQuestIds: day1.map((q) => q.template.id).toList(),
      );
      expect(day2.length, 3);
      expect(day2.map((q) => q.template.id).toSet(),
          isNot(day1.map((q) => q.template.id).toSet()));
    });

    test('RewardEngine prevents duplicate event processing and clock-rollback chest exploits', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = container.read(appControllerProvider.notifier);

      final now = DateTime(2026, 12, 6, 14, 0);
      final quests = container.read(appControllerProvider).effectiveDailyQuests;
      expect(quests.length, 3);

      // Idempotency: firing exact same eventId twice processes only once
      final ev = EngagementEvent(
        eventId: 'dup_test_ev_1',
        type: quests.first.template.triggerEvent,
        puzzleFamily: quests.first.template.puzzleFamily,
        value: 1,
        timestamp: now,
      );
      expect(ctrl.dispatchEngagementEvent(ev), isTrue);
      expect(ctrl.dispatchEngagementEvent(ev), isFalse);

      // Clock rollback protection: authoritativeNow refuses backward time jumps
      final clamped = RewardEngine.authoritativeNow(
        deviceNow: DateTime(2026, 12, 5, 10, 0),
        highestSeenIso: DateTime(2026, 12, 6, 14, 0).toIso8601String(),
      );
      expect(clamped, DateTime(2026, 12, 6, 14, 0));

      // Hint token consumption never goes negative
      expect(container.read(appControllerProvider).hintTokens, 2);
      expect(ctrl.consumeHintToken(), isTrue);
      expect(ctrl.consumeHintToken(), isTrue);
      expect(ctrl.consumeHintToken(), isFalse);
      expect(container.read(appControllerProvider).hintTokens, 0);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      container.dispose();
    });

    test('All 6 TactilePuzzleFamily generators produce 100% solvable puzzles across 180 seeds', () {
      expect(TactilePuzzleFamily.values.length, 6);
      for (final fam in TactilePuzzleFamily.values) {
        for (var d = 1; d <= 3; d++) {
          for (var s = 1; s <= 10; s++) {
            final spec = TactilePuzzleGenerator.generate(
              family: fam,
              difficulty: d,
              seed: s * 97 + d,
            );
            expect(
              TactilePuzzleValidator.isSolvable(spec),
              isTrue,
              reason: '${fam.name} d=$d seed=${spec.seed} must be solvable',
            );
          }
        }
      }
    });

    test('CollectiblesCatalog defines 30 items and blocks equipping locked themes/frames', () async {
      SharedPreferences.setMockInitialValues({});
      expect(CollectiblesCatalog.allItems.length, 30);

      final container = ProviderContainer(overrides: [
        adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
      ]);
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final ctrl = container.read(appControllerProvider.notifier);

      expect(ctrl.selectTheme('theme_ch1'), isTrue);
      expect(container.read(appControllerProvider).equippedThemeId, 'theme_ch1');
      expect(ctrl.selectTheme('theme_ch9'), isFalse);
      expect(ctrl.selectTheme(''), isTrue);
      expect(container.read(appControllerProvider).equippedThemeId, '');

      // Nudge rate limiting & block/unblock safety
      final firstFriendId = container.read(appControllerProvider).friendsList.first.id;
      expect(ctrl.nudgeFriend(firstFriendId, message: 'Great job!'), isTrue);
      expect(ctrl.nudgeFriend(firstFriendId, message: 'Spam'), isFalse);
      ctrl.blockOrRemoveFriend(firstFriendId, block: true);
      expect(container.read(appControllerProvider).blockedFriendIds.contains(firstFriendId), isTrue);
      expect(ctrl.nudgeFriend(firstFriendId), isFalse);
      ctrl.unblockFriend(firstFriendId);
      expect(container.read(appControllerProvider).blockedFriendIds.contains(firstFriendId), isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      container.dispose();
    });

    testWidgets('TactilePuzzleStudioScreen & CollectionScreen render cleanly without errors',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
          ],
          child: MaterialApp(
            theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
            home: const TactilePuzzleStudioScreen(
              initialFamily: TactilePuzzleFamily.shapeRotation,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Interactive Puzzle Studio'), findsOneWidget);
      await tester.tap(find.text('Circuit Path'));
      await tester.pumpAndSettle();
      expect(find.text('IN'), findsOneWidget);
      expect(find.text('OUT'), findsOneWidget);

      await tester.tap(find.text('Route Planning'));
      await tester.pumpAndSettle();
      expect(find.text('S'), findsOneWidget);
      expect(find.text('G'), findsOneWidget);

      await tester.tap(find.text('Paper Folding'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_checked_rounded), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
          home: const Scaffold(
            body: MysteryChestDialog(
              bonusXp: 50,
              bonusHearts: 1,
              bonusFreezes: 1,
              bonusHints: 2,
              resetLabel: 'Refreshes in 5h 0m',
              accentColor: Color(0xFF10B981),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mystery Chest Opened!'), findsOneWidget);
      expect(find.text('+50 XP'), findsOneWidget);
      expect(find.text('+2 Hints'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
          ],
          child: MaterialApp(
            theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
            home: const CollectionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Collectibles & Themes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('First-time users start on Simple (Tier 1) warm-ups before lifetime IRT climb', () {
      final repo = ItemRepository();
      final day1Workout = repo.buildDailyWorkout(
        todayFields: const [
          CognitiveField.fluidReasoning,
          CognitiveField.quantitativeReasoning,
        ],
        fieldTiers: const {
          CognitiveField.fluidReasoning: 3,
          CognitiveField.quantitativeReasoning: 3,
        },
        exposureHistory: const {},
        now: DateTime(2026, 12, 6),
        sessionSeed: 777,
        sessionsCompleted: 0,
        targetCount: 7,
      );
      expect(day1Workout.length, 7);
      expect(day1Workout.first.difficultyTier, 1);
      // Core items ascend gently by Elo rating
      for (var i = 1; i < day1Workout.length - 2; i++) {
        expect(day1Workout[i + 1].eloRating,
            greaterThanOrEqualTo(day1Workout[i].eloRating));
      }

      final placement = repo.buildPlacementQuiz(sessionSeed: 888);
      expect(placement.length, 18);
      expect(placement.first.difficultyTier, 1);
      expect(placement.last.eloRating, greaterThanOrEqualTo(placement.first.eloRating));
    });

    testWidgets('HomeSidebarDrawer & FriendsScreen mutual flame rows render cleanly',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          () => tester.platformDispatcher.clearAccessibilityFeaturesTestValue());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
          ],
          child: MaterialApp(
            theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
            home: const Scaffold(body: FriendsScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(FriendsScreen)),
      );
      final st = container.read(appControllerProvider);
      final ctrl = container.read(appControllerProvider.notifier);
      await tester.runAsync(() => ctrl.setAge(25));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('🔥'), findsWidgets);
      expect(find.textContaining('d streak'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
          home: Scaffold(
            body: HomeSidebarDrawer(
              state: st,
              controller: ctrl,
              chapter: CurriculumCatalog.chapterAt(1),
              activeUnitIdx: 1,
              testsLeft24h: 3,
              onOpenChapterSwitcher: () {},
              onOpenPuzzles: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Switch Chapter & Unit'), findsOneWidget);
      expect(find.text('Interactive Puzzle Studio'), findsOneWidget);
      expect(find.text('3/3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('TactilePuzzleValidator rejects dead-end waypoint requiring backtracking', () {
      // Waypoint 5 has neighbors 1, 4, 6, 9. Blocking 4, 6, 9 leaves only 1 open,
      // so no simple (non-revisiting) path 0 -> 5 -> 15 exists.
      expect(
        TactilePuzzleValidator.hasValidRouteViaWaypoint(
          rows: 4,
          cols: 4,
          waypoint: 5,
          blocked: const {4, 6, 9},
        ),
        isFalse,
      );
      expect(
        TactilePuzzleValidator.hasValidRouteViaWaypoint(
          rows: 4,
          cols: 4,
          waypoint: 5,
          blocked: const {4, 6},
        ),
        isTrue,
      );
    });

    testWidgets('MysteryChestDialog shows Skip button while animating', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
          home: const Scaffold(
            body: MysteryChestDialog(
              bonusXp: 25,
              bonusHints: 1,
              bonusHearts: 0,
              bonusFreezes: 0,
              accentColor: Color(0xFF5C11ED),
              resetLabel: 'Resets in 12h',
            ),
          ),
        ),
      );
      // Post-frame callback starts animation; pump 50ms into animation
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(find.text('Skip'), findsNothing);
    });

    test('EmojiAvatarEngine provides 12 starters (6M/6F) and renders all 12 expressions', () {
      expect(EmojiAvatarEngine.starterRecipes.length, 12);
      final males = EmojiAvatarEngine.starterRecipes.values
          .where((r) => r.gender == 'm')
          .length;
      final females = EmojiAvatarEngine.starterRecipes.values
          .where((r) => r.gender == 'f')
          .length;
      expect(males, 6);
      expect(females, 6);
      expect(EmojiAvatarEngine.allHairStyles.length, 19);
      expect(EmojiAvatarEngine.outfits.length, 7);
      expect(EmojiAvatarEngine.expressions.length, 12);

      for (final entry in EmojiAvatarEngine.starterRecipes.entries) {
        final svg = EmojiAvatarEngine.renderSvg(entry.value, size: 160);
        expect(svg.startsWith('<svg '), isTrue, reason: 'Starter ${entry.key}');
        expect(svg.endsWith('</svg>'), isTrue, reason: 'Starter ${entry.key}');
      }

      final base = EmojiAvatarEngine.starterRecipes['Aarav']!;
      for (final expr in EmojiAvatarEngine.expressions.keys) {
        final svg = EmojiAvatarEngine.renderSvg(
          base.copyWith(expression: expr),
          size: 160,
        );
        expect(svg.contains('<svg '), isTrue, reason: 'Expression $expr');
        expect(svg.contains('</svg>'), isTrue, reason: 'Expression $expr');
      }
    });

    test('KnowAvatarConfig JSON roundtrip preserves emojiRecipe', () {
      final aarav = EmojiAvatarEngine.starterRecipes['Aarav']!;
      final cfg = KnowAvatarConfig(
        usePhoto: false,
        genderStyle: 'male',
        presetId: 'Aarav',
        emojiRecipe: aarav.copyWith(hairColor: '#FF5500', glasses: 'round'),
      );
      final decoded = KnowAvatarConfig.fromJson(cfg.toJson());
      expect(decoded.emojiRecipe, isNotNull);
      expect(decoded.emojiRecipe!.gender, 'm');
      expect(decoded.emojiRecipe!.hairStyle, aarav.hairStyle);
      expect(decoded.emojiRecipe!.hairColor, '#FF5500');
      expect(decoded.emojiRecipe!.glasses, 'round');
    });

    testWidgets('KnowAvatar and EmojiAvatarStudioPanel render cleanly', (tester) async {
      final priya = EmojiAvatarEngine.starterRecipes['Priya']!;
      EmojiAvatarRecipe? updated;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  KnowAvatar(
                    config: KnowAvatarConfig(
                      genderStyle: 'female',
                      presetId: 'Priya',
                      emojiRecipe: priya,
                    ),
                    displayName: 'Priya',
                    size: 72,
                  ),
                  EmojiAvatarStudioPanel(
                    recipe: priya,
                    selectedStarterName: 'Priya',
                    onChanged: (r, _) => updated = r,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('12 Starters'), findsOneWidget);
      expect(find.text('Aarav'), findsOneWidget);
      expect(find.text('Priya'), findsOneWidget);
      await tester.tap(find.text('Leo'));
      await tester.pump();
      expect(updated, isNotNull);
      expect(updated!.gender, 'm');
    });

    testWidgets('HomeScreen shows First-Time Quick-Start Guide and progressive disclosure for new users', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.build(brightness: Brightness.light, comfortMode: false),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.textContaining('Start in 3 easy steps'), findsOneWidget);
      expect(find.text('Play Task 1 (~2 min)'), findsOneWidget);
      expect(find.text('Take the 60s Interactive Tour'), findsOneWidget);
      expect(find.text('Pick Your 3D Emoji Avatar'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Explore Quests, Hearts & Sound Suite'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Explore Quests, Hearts & Sound Suite'), findsOneWidget);
      expect(find.text('Daily Quests'), findsNothing);

      await tester.tap(find.text('Explore Quests, Hearts & Sound Suite'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.scrollUntilVisible(
        find.text('Daily Quests'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Daily Quests'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byTooltip('Dismiss guide'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byTooltip('Dismiss guide'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.textContaining('Start in 3 easy steps'), findsNothing);
    });

    test('Daily quest family filtering, broken streak repair, child sync & WCAG theme contrast work', () async {
      final slideQuest = DailyQuestCatalog.byId('puz_03')!;
      final filteredOut = DailyQuestCatalog.applyEvent(
        [DailyQuestProgress(template: slideQuest)],
        EngagementEvent(
          eventId: 'ev_null_fam',
          type: EngagementEventType.puzzleCompleted,
          value: 1,
          timestamp: DateTime(2026, 12, 10),
        ),
      );
      expect(filteredOut.first.current, 0);

      // WCAG AA contrast holds for all 10 Chapter accents in Light & Dark modes
      for (final ch in CurriculumCatalog.chapters) {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          final theme = AppTheme.build(
            brightness: brightness,
            comfortMode: false,
            accentOverride: ch.accentColor,
          );
          final p = theme.colorScheme.primary;
          final lumP = p.computeLuminance();
          final lumOn = theme.colorScheme.onPrimary.computeLuminance();
          final hi = lumP > lumOn ? lumP : lumOn;
          final lo = lumP > lumOn ? lumOn : lumP;
          expect((hi + 0.05) / (lo + 0.05), greaterThanOrEqualTo(4.5),
              reason: 'Ch.${ch.chapterIndex} ($brightness) onPrimary fails WCAG AA');
          if (brightness == Brightness.dark) {
            final lumSurf = KnowColors.dark.surface.computeLuminance();
            final hiS = lumP > lumSurf ? lumP : lumSurf;
            final loS = lumP > lumSurf ? lumSurf : lumP;
            expect((hiS + 0.05) / (loS + 0.05), greaterThanOrEqualTo(4.5),
                reason: 'Ch.${ch.chapterIndex} dark surface contrast fails WCAG AA');
          }
        }
      }

      // Collectible Theme and Frame unlock text match 3-day stride
      final ch2Theme = CollectiblesCatalog.byId('theme_ch2')!;
      expect(ch2Theme.unlockRequirement, contains('3-day streak'));

      final fiveDaysAgo = DateTime.now().subtract(const Duration(days: 5));
      final fiveDaysIso =
          '${fiveDaysAgo.year.toString().padLeft(4, '0')}-${fiveDaysAgo.month.toString().padLeft(2, '0')}-${fiveDaysAgo.day.toString().padLeft(2, '0')}';
      SharedPreferences.setMockInitialValues({
        'knowiq_profile_v2': jsonEncode({
          'userAge': 8,
          'hasCompletedBaseline': true,
          'streakDays': 6,
          'streakFreezes': 0,
          'lastSessionDate': fiveDaysIso,
          'lastCompletionDate': fiveDaysIso,
        }),
      });
      final container = ProviderContainer(
        overrides: [
          adGatewayProvider.overrideWithValue(const SimulatedAdGateway()),
        ],
      );
      container.read(appControllerProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final ctrl = container.read(appControllerProvider.notifier);
      await ctrl.setAge(8);
      final brokenState = container.read(appControllerProvider);
      expect(brokenState.childAge, 8);
      expect(brokenState.canRepairStreak, isTrue);
      expect(brokenState.brokenStreakDays, 6);
      ctrl.repairStreak();
      expect(container.read(appControllerProvider).streakDays, 6);

      ctrl.recordPlaySeconds(15 * 60);
      expect(container.read(appControllerProvider).isChildDailyCapReached, isTrue);

      // Independent sensory & motion toggles persist and sync SoundFxService
      ctrl.updateAccessibility(
        hapticsEnabled: false,
        celebrationEffectsEnabled: false,
        reducedMotion: true,
      );
      final sensoryState = container.read(appControllerProvider);
      expect(sensoryState.hapticsEnabled, isFalse);
      expect(sensoryState.celebrationEffectsEnabled, isFalse);
      expect(sensoryState.reducedMotion, isTrue);
      expect(SoundFxService.hapticsEnabled, isFalse);
      ctrl.updateAccessibility(hapticsEnabled: true, celebrationEffectsEnabled: true, reducedMotion: false);

      // Export & Restore backup round-trip + invalid JSON rejection
      final backup = ctrl.exportProfileBackupJson();
      expect(backup, contains('knowiqBackupVersion'));
      expect(await ctrl.importProfileBackupJson('{"invalid":true}'), isFalse);
      await ctrl.deleteAllLocalData();
      expect(container.read(appControllerProvider).userAge, isNull);
      expect(await ctrl.importProfileBackupJson(backup), isTrue);
      expect(container.read(appControllerProvider).userAge, 8);
      container.dispose();
    });
  });
}
