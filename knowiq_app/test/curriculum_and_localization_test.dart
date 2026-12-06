import 'package:flutter_test/flutter_test.dart';
import 'package:knowiq_app/core/l10n/app_strings.dart';
import 'package:knowiq_app/core/l10n/world_countries.dart';
import 'package:knowiq_app/core/widgets/know_brand_widgets.dart';
import 'package:knowiq_app/features/cognitive_engine/data/item_repository.dart';
import 'package:knowiq_app/features/cognitive_engine/domain/curriculum_catalog.dart';

void main() {
  group('KnowIQ? 10x10x10x10 Curriculum, 17-Language & 195-Country Localization, Multi-Domain Placement', () {
    test('WorldCountries lists all 195 sovereign states with flag emojis', () {
      expect(WorldCountries.all.length, 195);
      expect(WorldCountries.all.any((c) => c.code == 'IN' && c.name == 'India'), isTrue);
      expect(WorldCountries.all.any((c) => c.code == 'US' && c.name == 'United States'), isTrue);
      expect(WorldCountries.flagEmoji('IN'), '🇮🇳');
    });

    test('buildPlacementQuiz spans all 9 cognitive domains (not math-only)', () {
      final repo = ItemRepository();
      final placement = repo.buildPlacementQuiz(sessionSeed: 42);
      expect(placement.length, 18);
      expect(placement.map((q) => q.field).toSet().length, 9);
    });
    test('CurriculumCatalog defines 10 themed chapters with 8-20 units, 200-300 tasks/chapter, and 7-18 questions/task',
        () {
      expect(CurriculumCatalog.chapters.length, 10);
      var totalUnits = 0;
      var totalTasks = 0;
      var totalBonus = 0;
      final stylesSeen = <ChapterPathStyle>{};
      for (final ch in CurriculumCatalog.chapters) {
        stylesSeen.add(CurriculumCatalog.pathStyleForChapter(ch.chapterIndex));
        final units = CurriculumCatalog.unitsForChapter(ch.chapterIndex);
        expect(units.length, inInclusiveRange(8, 20));
        totalUnits += units.length;

        var chapterTasks = 0;
        for (final unit in units) {
          expect(unit.tasks.length, inInclusiveRange(15, 25));
          final bonus =
              CurriculumCatalog.bonusTasksForUnit(ch.chapterIndex, unit.unitIndex);
          expect(bonus.length, 2);
          totalBonus += bonus.length;
          for (final task in unit.tasks) {
            expect(task.questionCount, inInclusiveRange(7, 18));
            chapterTasks++;
            totalTasks++;
          }
        }
        expect(chapterTasks, inInclusiveRange(200, 300));
      }
      expect(totalUnits, 133);
      expect(totalTasks, CurriculumCatalog.totalStandardTasks);
      expect(totalBonus, CurriculumCatalog.totalBonusTasks);
      expect(totalBonus, 266);
      expect(stylesSeen.length, ChapterPathStyle.values.length);

      final startPos = CurriculumCatalog.progressPositionForSessions(0);
      expect(startPos.chapterIndex, 1);
      expect(startPos.unitIndex, 1);
      expect(startPos.taskIndexInUnit, 1);
    });

    test('AppStrings exposes deduplicated World Top 10 + India Top 10 (17 languages)',
        () {
      expect(AppStrings.supportedLanguages.length, 17);
      final codes = AppStrings.supportedLanguages.map((l) => l.code).toSet();
      expect(codes.length, 17);
      expect(codes.containsAll(const ['en', 'zh', 'hi', 'es', 'ar', 'fr', 'bn', 'pt', 'id', 'ur', 'mr', 'te', 'ta', 'gu', 'kn', 'or', 'ml']), isTrue);
      for (final lang in AppStrings.supportedLanguages) {
        expect(AppStrings.appOverview(lang.code).isNotEmpty, isTrue);
      }
    });

    test('KnowAvatarConfig round-trips Male/Female cartoon traits', () {
      const female = KnowAvatarConfig(
        genderStyle: 'female',
        hairStyle: 1,
        expression: 2,
        glasses: true,
      );
      final male = KnowAvatarConfig.fromJson(
        female.copyWith(genderStyle: 'male', hairStyle: 3).toJson(),
      );
      expect(male.genderStyle, 'male');
      expect(male.hairStyle, 3);
      expect(male.expression, 2);
      expect(male.glasses, isTrue);
    });

    test('CurriculumCatalog provides 2 themed Bonus Expeditions per unit (200 total)',
        () {
      var bonusTotal = 0;
      for (final ch in CurriculumCatalog.chapters) {
        for (var u = 1; u <= CurriculumCatalog.unitsPerChapter; u++) {
          final bonuses = CurriculumCatalog.bonusTasksForUnit(ch.chapterIndex, u);
          expect(bonuses.length, 2);
          bonusTotal += bonuses.length;
        }
      }
      expect(bonusTotal, 200);
    });
  });
}
