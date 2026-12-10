import 'package:flutter/material.dart';
import '../../cognitive_engine/domain/curriculum_catalog.dart';

enum CollectibleKind { crest, avatarFrame, theme }

enum CollectibleRarity {
  common('Common', Color(0xFF64748B)),
  uncommon('Uncommon', Color(0xFF10B981)),
  rare('Rare', Color(0xFF2563EB)),
  epic('Epic', Color(0xFF7C3AED)),
  legendary('Legendary', Color(0xFFD97706)),
  mythic('Mythic', Color(0xFFDB2777));

  final String label;
  final Color color;
  const CollectibleRarity(this.label, this.color);
}

class CollectibleItem {
  final String id;
  final CollectibleKind kind;
  final CollectibleRarity rarity;
  final int chapterIndex; // 1..10
  final String name;
  final String description;
  final String unlockRequirement;
  final Color accentColor;
  final IconData icon;
  final int? frameIndex; // 0..9 for avatarFrame items

  const CollectibleItem({
    required this.id,
    required this.kind,
    required this.rarity,
    required this.chapterIndex,
    required this.name,
    required this.description,
    required this.unlockRequirement,
    required this.accentColor,
    required this.icon,
    this.frameIndex,
  });
}

/// Complete 30-item Collectible Catalog across all 10 Chapters:
/// - 10 Chapter Crests (crest_ch1 .. crest_ch10)
/// - 10 Avatar Frames (frame_ch1 .. frame_ch10)
/// - 10 Unlockable Accent Themes (theme_ch1 .. theme_ch10)
abstract final class CollectiblesCatalog {
  static CollectibleRarity _rarityForChapter(int ch) {
    if (ch <= 2) return CollectibleRarity.common;
    if (ch <= 4) return CollectibleRarity.uncommon;
    if (ch <= 6) return CollectibleRarity.rare;
    if (ch <= 8) return CollectibleRarity.epic;
    if (ch == 9) return CollectibleRarity.legendary;
    return CollectibleRarity.mythic;
  }

  static final List<CollectibleItem> allItems = () {
    final items = <CollectibleItem>[];
    for (var ch = 1; ch <= CurriculumCatalog.chaptersCount; ch++) {
      final spec = CurriculumCatalog.chapterAt(ch);
      final rarity = _rarityForChapter(ch);
      final req = ch == 1
          ? 'Unlocked on Chapter 1 entry'
          : 'Reach Chapter $ch (${spec.title}) or ${(ch - 1) * 3}-day streak';

      items.add(
        CollectibleItem(
          id: 'crest_ch$ch',
          kind: CollectibleKind.crest,
          rarity: rarity,
          chapterIndex: ch,
          name: '${spec.title} Crest',
          description: '${spec.competitionTitle} chapter emblem',
          unlockRequirement: ch == 1
              ? 'Complete 1 unit or start Chapter 1'
              : 'Complete Chapter ${ch - 1} to unlock',
          accentColor: spec.accentColor,
          icon: spec.badgeIcon,
        ),
      );

      items.add(
        CollectibleItem(
          id: 'frame_ch$ch',
          kind: CollectibleKind.avatarFrame,
          rarity: rarity,
          chapterIndex: ch,
          name: '${spec.title} Frame',
          description: 'Tapered gradient halo for profile & leagues',
          unlockRequirement: ch == 1
              ? 'Starter Avatar Frame'
              : 'Reach Ch.$ch or ${(ch - 1) * 3}-day streak',
          accentColor: spec.accentColor,
          icon: Icons.verified_rounded,
          frameIndex: ch - 1,
        ),
      );

      items.add(
        CollectibleItem(
          id: 'theme_ch$ch',
          kind: CollectibleKind.theme,
          rarity: rarity,
          chapterIndex: ch,
          name: '${spec.title} Palette',
          description: 'Applies ${spec.eraLabel} primary accent across UI cards',
          unlockRequirement: req,
          accentColor: spec.accentColor,
          icon: Icons.palette_rounded,
        ),
      );
    }
    return List<CollectibleItem>.unmodifiable(items);
  }();

  static CollectibleItem? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final c in allItems) {
      if (c.id == id) return c;
    }
    return null;
  }

  static bool isUnlocked({
    required CollectibleItem item,
    required int highestChapterReached,
    required int streakDays,
    required int sessionsCompleted,
  }) {
    if (item.chapterIndex <= 1) {
      if (item.kind == CollectibleKind.crest) {
        return sessionsCompleted >= 1 || highestChapterReached >= 2;
      }
      return true;
    }
    return highestChapterReached >= item.chapterIndex ||
        streakDays >= (item.chapterIndex - 1) * 3;
  }
}
