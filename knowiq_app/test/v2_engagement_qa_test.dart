import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/theme/app_theme.dart';
import 'package:knowiq_app/features/app_state/app_controller.dart';
import 'package:knowiq_app/features/gamification/domain/collectibles_catalog.dart';
import 'package:knowiq_app/features/gamification/domain/daily_quest_catalog.dart';
import 'package:knowiq_app/features/gamification/domain/reward_engine.dart';
import 'package:knowiq_app/features/gamification/presentation/collection_screen.dart';
import 'package:knowiq_app/features/gamification/presentation/mystery_chest_dialog.dart';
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
  });
}
